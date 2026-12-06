import 'package:flutter/material.dart';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:restaurant/app/models/user_model.dart';
import 'package:restaurant/app/modules/all_orders/views/all_orders_view.dart';
import 'package:restaurant/constant_widgets/no_data_view.dart';
import 'package:restaurant/themes/common_ui.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/app/modules/all_support_ticket/views/all_support_ticket_view.dart';
import 'package:restaurant/app/modules/help_support/views/help_support_view.dart';
import 'package:restaurant/app/widget/global_widgets.dart';
import 'package:restaurant/app/widget/network_image_widget.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/themes/responsive.dart';
import 'package:restaurant/utils/dark_theme_provider.dart';
import 'package:restaurant/utils/fire_store_utils.dart';

import '../../../../themes/app_fonts.dart';
import '../controllers/help_controller.dart';

class HelpView extends GetView<HelpController> {
  const HelpView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
        init: HelpController(),
        builder: (controller) {
          final order = controller.orderModel.value;
          final items = order.items ?? [];
          return Container(
            width: Responsive.width(100, context),
            height: Responsive.height(100, context),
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
                appBar: UiInterface.customAppBar(
                    backgroundColor: Colors.transparent,
                    context,
                    themeChange,
                    "".tr,
                    actions: []),
                body: controller.isLoading.value
                    ? Constant.loader()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextCustom(
                                  title: "Help & Support".tr,
                                  fontSize: 28,
                                  fontFamily: FontFamily.bold,
                                ),
                                spaceH(height: 4),
                                TextCustom(
                                  title:
                                      "Get assistance with your orders, payments, deliveries, and account-related queries."
                                          .tr,
                                  fontSize: 16,
                                  maxLine: 2,
                                  textAlign: TextAlign.start,
                                ),
                              ],
                            ),
                          ),
                          spaceH(height: 20),
                          Expanded(
                            child: controller.isLoading.value
                                ? Constant.loader()
                                : (order.id == null || order.id!.isEmpty)
                                    ? NoDataView(
                                        themeChange: themeChange,
                                        title: "No Recent Orders Available".tr)
                                    : SingleChildScrollView(
                                        physics: const BouncingScrollPhysics(),
                                        child: Column(
                                          children: [
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 16),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  TextCustom(
                                                    title: "RECENT ORDER".tr,
                                                    fontSize: 16,
                                                    fontFamily: FontFamily.bold,
                                                    color: themeChange
                                                            .isDarkTheme()
                                                        ? AppThemeData.grey50
                                                        : AppThemeData.grey1000,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.all(8.0),
                                              child: Container(
                                                padding: EdgeInsets.all(16),
                                                // margin: EdgeInsets.only(left: 16, right: 16, bottom: 16),
                                                decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                    color: themeChange
                                                            .isDarkTheme()
                                                        ? AppThemeData
                                                            .surface1000
                                                        : AppThemeData.grey100),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Flexible(
                                                          child: FutureBuilder<
                                                              UserModel?>(
                                                            future: FireStoreUtils
                                                                .getCustomerUserProfile(controller
                                                                    .orderModel
                                                                    .value
                                                                    .customerId
                                                                    .toString()),
                                                            builder: (context,
                                                                AsyncSnapshot<
                                                                        UserModel?>
                                                                    snapshot) {
                                                              if (!snapshot
                                                                  .hasData) {
                                                                return const SizedBox();
                                                              }
                                                              UserModel
                                                                  customerUserModel =
                                                                  snapshot.data ??
                                                                      UserModel();
                                                              return Row(
                                                                children: [
                                                                  SizedBox(
                                                                    height: 46,
                                                                    width: 46,
                                                                    child:
                                                                        NetworkImageWidget(
                                                                      borderRadius:
                                                                          2000,
                                                                      imageUrl:
                                                                          customerUserModel
                                                                              .profilePic!,
                                                                      isProfile:
                                                                          true,
                                                                    ),
                                                                  ),
                                                                  spaceW(
                                                                      width:
                                                                          12),
                                                                  Expanded(
                                                                    child:
                                                                        TextCustom(
                                                                      title: customerUserModel
                                                                          .fullNameString(),
                                                                      fontSize:
                                                                          16,
                                                                      maxLine:
                                                                          2,
                                                                      textAlign:
                                                                          TextAlign
                                                                              .start,
                                                                      fontFamily:
                                                                          FontFamily
                                                                              .medium,
                                                                      color: themeChange.isDarkTheme()
                                                                          ? AppThemeData
                                                                              .grey100
                                                                          : AppThemeData
                                                                              .grey900,
                                                                    ),
                                                                  ),
                                                                ],
                                                              );
                                                            },
                                                          ),
                                                        ),
                                                        spaceW(width: 8),
                                                        Container(
                                                          height: 32,
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  horizontal:
                                                                      10,
                                                                  vertical: 6),
                                                          decoration:
                                                              BoxDecoration(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        4),
                                                            color: themeChange
                                                                    .isDarkTheme()
                                                                ? AppThemeData
                                                                    .success600
                                                                : AppThemeData
                                                                    .success50,
                                                          ),
                                                          alignment:
                                                              Alignment.center,
                                                          child: TextCustom(
                                                            title:
                                                                "Completed".tr,
                                                            fontSize: 12,
                                                            fontFamily:
                                                                FontFamily.bold,
                                                            color: AppThemeData
                                                                .success300,
                                                          ),
                                                        )
                                                      ],
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Row(
                                                      children: [
                                                        Expanded(
                                                          child: TextCustom(
                                                            title: controller
                                                                    .orderModel
                                                                    .value
                                                                    .customerAddress
                                                                    ?.address ??
                                                                "",
                                                            fontSize: 13,
                                                            color: AppThemeData
                                                                .grey600,
                                                            maxLine: 3,
                                                            textAlign:
                                                                TextAlign.start,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    Padding(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          vertical: 6),
                                                      child: Divider(
                                                        color: themeChange
                                                                .isDarkTheme()
                                                            ? AppThemeData
                                                                .grey700
                                                            : AppThemeData
                                                                .grey300,
                                                      ),
                                                    ),
                                                    ListView.builder(
                                                      shrinkWrap: true,
                                                      physics:
                                                          const NeverScrollableScrollPhysics(),
                                                      itemCount: items.length,
                                                      itemBuilder:
                                                          (context, index) {
                                                        final cartModel =
                                                            items[index];

                                                        return Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          children: [
                                                            Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                      vertical:
                                                                          4),
                                                              child: Row(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  SvgPicture
                                                                      .asset(
                                                                    "assets/icons/ic_veg.svg",
                                                                    colorFilter:
                                                                        ColorFilter
                                                                            .mode(
                                                                      AppThemeData
                                                                          .success300,
                                                                      BlendMode
                                                                          .srcIn,
                                                                    ),
                                                                  ),
                                                                  spaceW(
                                                                      width: 5),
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
                                                                  Expanded(
                                                                    child:
                                                                        TextCustom(
                                                                      title:
                                                                          cartModel.productName ??
                                                                              '',
                                                                      color: themeChange.isDarkTheme()
                                                                          ? AppThemeData
                                                                              .grey50
                                                                          : AppThemeData
                                                                              .grey1000,
                                                                      fontFamily:
                                                                          FontFamily
                                                                              .bold,
                                                                      textAlign:
                                                                          TextAlign
                                                                              .start,
                                                                      fontSize:
                                                                          16,
                                                                      maxLine:
                                                                          3,
                                                                    ),
                                                                  ),
                                                                  spaceW(
                                                                      width:
                                                                          10),
                                                                  TextCustom(
                                                                    title: Constant
                                                                        .amountShow(
                                                                      amount: cartModel
                                                                          .totalAmount
                                                                          .toString(),
                                                                    ),
                                                                    color: themeChange.isDarkTheme()
                                                                        ? AppThemeData
                                                                            .grey50
                                                                        : AppThemeData
                                                                            .grey1000,
                                                                    fontFamily:
                                                                        FontFamily
                                                                            .medium,
                                                                    fontSize:
                                                                        16,
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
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
                                                              Padding(
                                                                padding:
                                                                    const EdgeInsets
                                                                        .only(
                                                                        left:
                                                                            28,
                                                                        top: 3),
                                                                child: Row(
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    TextCustom(
                                                                        title:
                                                                            "${cartModel.variation!.name} : ",
                                                                        fontSize:
                                                                            14,
                                                                        fontFamily:
                                                                            FontFamily
                                                                                .light,
                                                                        textAlign:
                                                                            TextAlign
                                                                                .start,
                                                                        maxLine:
                                                                            1,
                                                                        color: themeChange.isDarkTheme()
                                                                            ? AppThemeData.grey400
                                                                            : AppThemeData.grey600),
                                                                    Expanded(
                                                                      child:
                                                                          TextCustom(
                                                                        title: cartModel.variation!.optionList!.first.name ??
                                                                            '',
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
                                                              ),
                                                            if (cartModel
                                                                        .addOns !=
                                                                    null &&
                                                                cartModel
                                                                    .addOns!
                                                                    .isNotEmpty)
                                                              Padding(
                                                                padding:
                                                                    const EdgeInsets
                                                                        .only(
                                                                        left:
                                                                            28,
                                                                        top: 3),
                                                                child: Row(
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    TextCustom(
                                                                        title: "Addons : "
                                                                            .tr,
                                                                        fontSize:
                                                                            14,
                                                                        fontFamily:
                                                                            FontFamily
                                                                                .light,
                                                                        textAlign:
                                                                            TextAlign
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
                                                                            .map((addon) =>
                                                                                addon['name'])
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
                                                              ),
                                                            if (index !=
                                                                items.length -
                                                                    1)
                                                              Padding(
                                                                padding:
                                                                    paddingEdgeInsets(
                                                                        vertical:
                                                                            12,
                                                                        horizontal:
                                                                            12),
                                                                child:
                                                                    LayoutBuilder(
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
                                                                          width:
                                                                              3,
                                                                          height:
                                                                              1,
                                                                          child:
                                                                              DecoratedBox(
                                                                            decoration:
                                                                                BoxDecoration(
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
                                                    const SizedBox(height: 8),
                                                    Row(
                                                      children: [
                                                        Expanded(
                                                          child: TextCustom(
                                                            title: Constant
                                                                .timestampToDateWithTime(
                                                                    controller
                                                                        .orderModel
                                                                        .value
                                                                        .createdAt!),
                                                            fontSize: 12,
                                                            color: AppThemeData
                                                                .grey500,
                                                            textAlign:
                                                                TextAlign.start,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            width: 6),
                                                        GestureDetector(
                                                          onTap: () {
                                                            Get.to(
                                                                const HelpSupportView(),
                                                                arguments: {
                                                                  "orderId":
                                                                      controller
                                                                          .orderModel
                                                                          .value
                                                                          .id
                                                                });
                                                          },
                                                          child: TextCustom(
                                                            title: "Help".tr,
                                                            fontSize: 14,
                                                            fontFamily:
                                                                FontFamily.bold,
                                                            color: AppThemeData
                                                                .secondary300,
                                                            textAlign: TextAlign
                                                                .center,
                                                            isUnderLine: true,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.all(8.0),
                                              child: InkWell(
                                                onTap: () {
                                                  Get.to(() =>
                                                      const AllOrdersView());
                                                },
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12),
                                                      color: themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData
                                                              .surface1000
                                                          : AppThemeData
                                                              .grey100),
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 16,
                                                      vertical: 14),
                                                  child: Row(
                                                    children: [
                                                      Expanded(
                                                        child: TextCustom(
                                                          title:
                                                              "Issues with Previous Orders"
                                                                  .tr,
                                                          fontSize: 16,
                                                          textAlign:
                                                              TextAlign.start,
                                                        ),
                                                      ),
                                                      Icon(
                                                        Icons.arrow_forward_ios,
                                                        size: 16,
                                                        color: AppThemeData
                                                            .grey500,
                                                      )
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                            spaceH(height: 16),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 16),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  TextCustom(
                                                    title:
                                                        "CONVERSATION ARCHIVE"
                                                            .tr,
                                                    fontSize: 16,
                                                    fontFamily: FontFamily.bold,
                                                    color: themeChange
                                                            .isDarkTheme()
                                                        ? AppThemeData.grey50
                                                        : AppThemeData.grey1000,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            spaceH(height: 10),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 0),
                                              child: InkWell(
                                                onTap: () {
                                                  Get.to(() =>
                                                      const AllSupportTicketView());
                                                },
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12),
                                                      color: themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData
                                                              .surface1000
                                                          : AppThemeData
                                                              .grey100),
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 16,
                                                      vertical: 14),
                                                  child: Row(
                                                    children: [
                                                      Expanded(
                                                        child: TextCustom(
                                                          title:
                                                              "All Support Tickets"
                                                                  .tr,
                                                          fontSize: 16,
                                                          textAlign:
                                                              TextAlign.start,
                                                        ),
                                                      ),
                                                      Icon(
                                                        Icons.arrow_forward_ios,
                                                        size: 16,
                                                        color: AppThemeData
                                                            .grey500,
                                                      )
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                          ),
                        ],
                      )),
          );
        });
  }
}

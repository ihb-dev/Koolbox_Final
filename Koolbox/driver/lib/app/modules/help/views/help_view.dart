import 'package:driver/app/models/vendor_model.dart';
import 'package:driver/app/modules/all_support_ticket/views/all_support_ticket_view.dart';
import 'package:driver/app/modules/help_support/views/help_support_view.dart';
import 'package:driver/app/modules/orders_screen/controllers/orders_screen_controller.dart';
import 'package:driver/app/modules/orders_screen/views/orders_screen_view.dart';
import 'package:driver/app/widget/global_widgets.dart';
import 'package:driver/app/widget/network_image_widget.dart';
import 'package:driver/app/widget/text_widget.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/constant_widget/container_custom.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/common_ui.dart';
import 'package:driver/themes/font_family.dart';
import 'package:driver/themes/responsive.dart';
import 'package:driver/utils/dark_theme_provider.dart';
import 'package:driver/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:driver/constant_widget/no_data_view.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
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
                        ? [const Color(0xff01190B), const Color(0xff1C1C22)]
                        : [const Color(0xffE6FEF1), const Color(0xffFFFFFF)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter)),
            child: Scaffold(
                backgroundColor: Colors.transparent,
                appBar: UiInterface.customAppBar(
                  context,
                  themeChange,
                  () {
                    Get.back();
                  },
                ),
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
                                  fontWeight: FontWeight.w700,
                                  fontFamily: FontFamily.bold,
                                ),
                                spaceH(height: 4),
                                TextCustom(
                                  title:
                                      "Get assistance with your orders, payments, deliveries, and account-related queries."
                                          .tr,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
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
                                          title:
                                              "No recent completed orders available"
                                                  .tr,
                                          maxLines: 2,
                                        )
                                      : SingleChildScrollView(
                                          physics:
                                              const BouncingScrollPhysics(),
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
                                                      fontFamily:
                                                          FontFamily.bold,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData.grey50
                                                          : AppThemeData
                                                              .grey1000,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: ContainerCustomSub(
                                                  // margin: EdgeInsets.only(left: 16, right: 16, bottom: 16),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: [
                                                          Flexible(
                                                            child: FutureBuilder<
                                                                VendorModel?>(
                                                              future: FireStoreUtils
                                                                  .getVendorUserData(controller
                                                                          .orderModel
                                                                          .value
                                                                          .vendorId ??
                                                                      ""),
                                                              builder: (context,
                                                                  AsyncSnapshot<
                                                                          VendorModel?>
                                                                      snapshot) {
                                                                VendorModel
                                                                    customerUserModel =
                                                                    VendorModel();
                                                                if (!snapshot
                                                                    .hasData) {
                                                                  return Container();
                                                                }
                                                                customerUserModel =
                                                                    snapshot
                                                                        .data!;
                                                                return Row(
                                                                  children: [
                                                                    SizedBox(
                                                                      height:
                                                                          46,
                                                                      width: 46,
                                                                      child:
                                                                          NetworkImageWidget(
                                                                        borderRadius:
                                                                            2000,
                                                                        imageUrl:
                                                                            customerUserModel.coverImage!,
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
                                                                            .vendorName
                                                                            .toString(),
                                                                        fontSize:
                                                                            16,
                                                                        maxLine:
                                                                            2,
                                                                        textAlign:
                                                                            TextAlign.start,
                                                                        fontFamily:
                                                                            FontFamily.medium,
                                                                        color: themeChange.isDarkTheme()
                                                                            ? AppThemeData.grey100
                                                                            : AppThemeData.grey900,
                                                                      ),
                                                                    ),
                                                                  ],
                                                                );
                                                              },
                                                            ),
                                                          ),
                                                          Container(
                                                            height: 32,
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                                    horizontal:
                                                                        10,
                                                                    vertical:
                                                                        6),
                                                            decoration:
                                                                BoxDecoration(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          4),
                                                              color: themeChange.isDarkTheme()
                                                                  ? AppThemeData
                                                                      .success600
                                                                  : AppThemeData
                                                                      .success50,
                                                            ),
                                                            alignment: Alignment
                                                                .center,
                                                            child: TextCustom(
                                                              title: "Completed"
                                                                  .tr,
                                                              fontSize: 12,
                                                              fontFamily:
                                                                  FontFamily
                                                                      .bold,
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
                                                                      .vendorAddress
                                                                      ?.address ??
                                                                  "",
                                                              fontSize: 13,
                                                              color:
                                                                  AppThemeData
                                                                      .grey600,
                                                              maxLine: 3,
                                                              textAlign:
                                                                  TextAlign
                                                                      .start,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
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
                                                                MainAxisSize
                                                                    .min,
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
                                                                      color: AppThemeData
                                                                          .success300,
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
                                                                      textAlign:
                                                                          TextAlign
                                                                              .start,
                                                                      fontSize:
                                                                          16,
                                                                    ),
                                                                    Expanded(
                                                                      child:
                                                                          TextCustom(
                                                                        title: cartModel.productName ??
                                                                            '',
                                                                        color: themeChange.isDarkTheme()
                                                                            ? AppThemeData.grey50
                                                                            : AppThemeData.grey1000,
                                                                        fontFamily:
                                                                            FontFamily.bold,
                                                                        textAlign:
                                                                            TextAlign.start,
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
                                                                          top:
                                                                              3),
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
                                                                          top:
                                                                              3),
                                                                  child: Row(
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .start,
                                                                    children: [
                                                                      TextCustom(
                                                                          title:
                                                                              "Addons : ",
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
                                                                ),
                                                              if (index !=
                                                                  items.length -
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
                                                                          (constraints.constrainWidth() / 6)
                                                                              .floor(),
                                                                          (index) =>
                                                                              SizedBox(
                                                                            width:
                                                                                3,
                                                                            height:
                                                                                1,
                                                                            child:
                                                                                DecoratedBox(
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
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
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
                                                      Row(
                                                        children: [
                                                          Expanded(
                                                            child: TextCustom(
                                                              title: Constant
                                                                  .timestampToDateTime(
                                                                      controller
                                                                          .orderModel
                                                                          .value
                                                                          .createdAt!),
                                                              fontSize: 12,
                                                              color:
                                                                  AppThemeData
                                                                      .grey500,
                                                              textAlign:
                                                                  TextAlign
                                                                      .start,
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
                                                                  FontFamily
                                                                      .bold,
                                                              color: AppThemeData
                                                                  .secondary300,
                                                              textAlign:
                                                                  TextAlign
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
                                                    final controller = Get.put(
                                                        OrdersScreenController());
                                                    controller
                                                        .openCompletedTab();

                                                    Get.to(() =>
                                                        const OrdersScreenView());
                                                  },
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                  child: ContainerCustomSub(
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
                                                          Icons
                                                              .arrow_forward_ios,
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
                                                      fontFamily:
                                                          FontFamily.bold,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData.grey50
                                                          : AppThemeData
                                                              .grey1000,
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
                                                  child: ContainerCustomSub(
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
                                                          Icons
                                                              .arrow_forward_ios,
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
                                        ))
                        ],
                      )),
          );
        });
  }
}

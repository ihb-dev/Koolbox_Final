import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/app/models/subscription_plan_model.dart';
import 'package:restaurant/app/modules/subscription_plans/views/subscription_payment_screen.dart';
import 'package:restaurant/app/widget/global_widgets.dart';
import 'package:restaurant/app/widget/network_image_widget.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant/show_toast_dialogue.dart';
import 'package:restaurant/constant_widgets/no_data_view.dart';
import 'package:restaurant/constant_widgets/round_shape_button.dart';
import 'package:restaurant/themes/app_fonts.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/themes/common_ui.dart';
import 'package:restaurant/themes/responsive.dart';
import 'package:restaurant/utils/dark_theme_provider.dart';

import '../controllers/subscription_plans_controller.dart';

class SubscriptionPlansView extends GetView<SubscriptionPlansController> {
  final bool isFromProfile;

  const SubscriptionPlansView({super.key, this.isFromProfile = false});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return GetX<SubscriptionPlansController>(
      init: SubscriptionPlansController(),
      builder: (controller) {
        return Container(
          width: Responsive.width(100, context),
          height: Responsive.height(100, context),
          decoration: BoxDecoration(
              gradient: LinearGradient(
                  stops: const [0.1, 0.3],
                  colors: themeChange.isDarkTheme()
                      ? [const Color(0xff180202), const Color(0xff1C1C22)]
                      : [const Color(0xffFDE7E7), const Color(0xffFFFFFF)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter)),
          child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: isFromProfile
                  ? UiInterface.customAppBar(context, themeChange, "",
                      backgroundColor: Colors.transparent)
                  : null,
              bottomNavigationBar: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: RoundShapeButton(
                    title: "Continue",
                    buttonColor: AppThemeData.primary300,
                    buttonTextColor: AppThemeData.primaryWhite,
                    onTap: () {
                      if (controller.selectedSubscription.value.id == null) {
                        ShowToastDialog.toast(
                            "Please Select Subscription Plan".tr);
                        return;
                      }

                      if (controller.selectedSubscription.value.type == "free" ||
                          controller.selectedSubscription.value.price == null ||
                          controller.selectedSubscription.value.price ==
                              '0.0' ||
                          controller.selectedSubscription.value.price == '0') {
                        controller.completeSubscription();
                        return;
                      }
                      showModalBottomSheet(
                          isScrollControlled: true,
                          context: context,
                          backgroundColor: themeChange.isDarkTheme()
                              ? AppThemeData.grey900
                              : AppThemeData.grey100,
                          builder: (context) {
                            return ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: FractionallySizedBox(
                                    heightFactor: .8,
                                    child: SubscriptionPaymentScreen(
                                        isFromProfile: isFromProfile)));
                          });
                    },
                    size: Size(0, 48)),
              ),
              body: Padding(
                padding: EdgeInsets.fromLTRB(
                    16,
                    isFromProfile
                        ? 16
                        : MediaQuery.of(context).padding.top + 16,
                    16,
                    0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextCustom(
                      title: "Subscription Plans".tr,
                      fontSize: 28,
                      maxLine: 2,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.grey100
                          : AppThemeData.grey1000,
                      fontFamily: FontFamily.bold,
                      textAlign: TextAlign.start,
                    ),
                    spaceH(height: 2),
                    TextCustom(
                      title:
                          "Choose a subscription plan to unlock premium features, boost your restaurant visibility, and grow your orders."
                              .tr,
                      fontSize: 16,
                      maxLine: 3,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.grey400
                          : AppThemeData.grey600,
                      fontFamily: FontFamily.regular,
                      textAlign: TextAlign.start,
                    ),
                    spaceH(height: 32),
                    Expanded(
                      child: SingleChildScrollView(
                        child: controller.isLoading.value
                            ? Constant.loader()
                            : controller.subscriptionPlanList.isEmpty
                                ? Padding(
                                    padding: const EdgeInsets.only(top: 150),
                                    child: NoDataView(
                                        themeChange: themeChange,
                                        title: "No Subscription Plan Available"
                                            .tr),
                                  )
                                : ListView.builder(
                                    shrinkWrap: true,
                                    padding: EdgeInsets.zero,
                                    physics: NeverScrollableScrollPhysics(),
                                    itemCount:
                                        controller.subscriptionPlanList.length,
                                    itemBuilder: (context, index) {
                                      SubscriptionPlanModel subscription =
                                          controller
                                              .subscriptionPlanList[index];
                                      return Obx(
                                        () => GestureDetector(
                                          onTap: () {
                                            controller.selectedSubscription
                                                .value = subscription;
                                          },
                                          child: Container(
                                            margin: EdgeInsets.only(bottom: 16),
                                            padding: EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                color: controller
                                                            .selectedSubscription
                                                            .value
                                                            .id ==
                                                        subscription.id
                                                    ? themeChange.isDarkTheme()
                                                        ? AppThemeData
                                                            .primary600
                                                        : AppThemeData.primary50
                                                    : Colors.transparent,
                                                border: Border.all(
                                                    color: controller
                                                                .selectedSubscription
                                                                .value
                                                                .id ==
                                                            subscription.id
                                                        ? AppThemeData
                                                            .primary300
                                                        : themeChange
                                                                .isDarkTheme()
                                                            ? AppThemeData
                                                                .grey700
                                                            : AppThemeData
                                                                .grey300)),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    TextCustom(
                                                      title: subscription.title
                                                          .toString(),
                                                      fontSize: 18,
                                                      fontFamily:
                                                          FontFamily.bold,
                                                    ),
                                                    NetworkImageWidget(
                                                        imageUrl: subscription
                                                            .image
                                                            .toString(),
                                                        height: 32,
                                                        width: 32,
                                                        borderRadius: 50),
                                                  ],
                                                ),
                                                Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    TextCustom(
                                                      title: subscription
                                                          .description
                                                          .toString(),
                                                      fontSize: 14,
                                                      maxLine: 2,
                                                      fontFamily:
                                                          FontFamily.medium,
                                                      color:
                                                          AppThemeData.grey500,
                                                      textAlign:
                                                          TextAlign.start,
                                                    ),
                                                    spaceH(height: 8),
                                                    Container(
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                              horizontal: 10,
                                                              vertical: 2),
                                                      decoration: BoxDecoration(
                                                          color: themeChange
                                                                  .isDarkTheme()
                                                              ? AppThemeData
                                                                  .grey900
                                                              : AppThemeData
                                                                  .grey200,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8)),
                                                      child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: [
                                                          TextCustom(
                                                            title: (subscription.type ==
                                                                        "free" &&
                                                                    (subscription.price ==
                                                                            null ||
                                                                        subscription
                                                                            .price!
                                                                            .isEmpty ||
                                                                        subscription.price ==
                                                                            "0"))
                                                                ? "Free".tr
                                                                : Constant.amountShow(
                                                                    amount: subscription
                                                                        .price
                                                                        .toString()),
                                                            fontSize: 20,
                                                            fontFamily:
                                                                FontFamily
                                                                    .medium,
                                                            color: themeChange
                                                                    .isDarkTheme()
                                                                ? AppThemeData
                                                                    .grey50
                                                                : AppThemeData
                                                                    .grey900,
                                                          ),
                                                          TextCustom(
                                                            title: subscription
                                                                        .expireDays ==
                                                                    "-1"
                                                                ? "Unlimited Days"
                                                                    .tr
                                                                : "Expire_d"
                                                                    .trParams({
                                                                    "days": subscription
                                                                        .expireDays
                                                                        .toString()
                                                                  }),
                                                            fontSize: 14,
                                                            fontFamily:
                                                                FontFamily
                                                                    .regular,
                                                            color: AppThemeData
                                                                .danger300,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    spaceH(height: 8),
                                                    subscriptionFeatureRow(
                                                        themeChange:
                                                            themeChange,
                                                        title: "accept_orders"
                                                            .trParams({
                                                          "count": subscription
                                                                      .totalOrders ==
                                                                  "-1"
                                                              ? "Unlimited"
                                                              : subscription
                                                                  .totalOrders
                                                                  .toString()
                                                        }),
                                                        // title: "Accept up to ${subscription.totalOrders == "-1" ? "Unlimited" : subscription.totalOrders} orders",
                                                        icon:
                                                            "assets/icons/ic_order_2.svg"),
                                                    spaceH(height: 4),
                                                    subscriptionFeatureRow(
                                                        themeChange:
                                                            themeChange,
                                                        title: "add_menu_items"
                                                            .trParams({
                                                          "count": subscription
                                                                      .totalProducts ==
                                                                  "-1"
                                                              ? "Unlimited"
                                                              : subscription
                                                                  .totalProducts
                                                                  .toString()
                                                        }),
                                                        // title: "Add up to ${subscription.totalProducts == "-1" ? "Unlimited" : subscription.totalProducts} menu items",
                                                        icon:
                                                            "assets/icons/ic_product.svg"),
                                                    spaceH(height: 4),
                                                    Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        SvgPicture.asset(
                                                          subscription
                                                                  .isSelfDelivery!
                                                              ? "assets/icons/ic_check.svg"
                                                              : "assets/icons/ic_close.svg",
                                                          height: 20,
                                                          width: 20,
                                                        ),
                                                        SizedBox(width: 6),
                                                        TextCustom(
                                                          title: subscription
                                                                  .isSelfDelivery!
                                                              ? "Self delivery Available"
                                                                  .tr
                                                              : "Self delivery Not Included"
                                                                  .tr,
                                                          fontSize: 14,
                                                          fontFamily:
                                                              FontFamily.medium,
                                                          maxLine: 1,
                                                          color: themeChange
                                                                  .isDarkTheme()
                                                              ? AppThemeData
                                                                  .grey400
                                                              : AppThemeData
                                                                  .grey700,
                                                        ),
                                                      ],
                                                    ),
                                                    spaceH(height: 4),
                                                    Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        SvgPicture.asset(
                                                          subscription
                                                                  .isAdminCommissionDeduct!
                                                              ? "assets/icons/ic_check.svg"
                                                              : "assets/icons/ic_close.svg",
                                                          height: 20,
                                                          width: 20,
                                                        ),
                                                        SizedBox(width: 6),
                                                        TextCustom(
                                                          title: subscription
                                                                  .isAdminCommissionDeduct!
                                                              ? "Admin Commission Apply"
                                                                  .tr
                                                              : "No Admin Commission"
                                                                  .tr,
                                                          fontSize: 14,
                                                          fontFamily:
                                                              FontFamily.medium,
                                                          maxLine: 1,
                                                          color: themeChange
                                                                  .isDarkTheme()
                                                              ? AppThemeData
                                                                  .grey400
                                                              : AppThemeData
                                                                  .grey700,
                                                        ),
                                                      ],
                                                    )
                                                  ],
                                                )
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                      ),
                    )
                  ],
                ),
              )),
        );
      },
    );
  }
}

Row subscriptionFeatureRow(
    {required themeChange, required String title, required String icon}) {
  return Row(
    children: [
      SvgPicture.asset(
        icon,
        height: 20,
        width: 20,
        colorFilter: ColorFilter.mode(
            themeChange.isDarkTheme()
                ? AppThemeData.grey400
                : AppThemeData.grey700,
            BlendMode.srcIn),
      ),
      spaceW(width: 8),
      TextCustom(
        title: title,
        fontSize: 14,
        maxLine: 1,
        fontFamily: FontFamily.medium,
        color: themeChange.isDarkTheme()
            ? AppThemeData.grey400
            : AppThemeData.grey700,
      ),
      spaceW(width: 12),
    ],
  );
}

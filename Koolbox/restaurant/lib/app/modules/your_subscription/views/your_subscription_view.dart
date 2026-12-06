import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/app/models/subscription_history_model.dart';
import 'package:restaurant/app/widget/global_widgets.dart';
import 'package:restaurant/app/widget/network_image_widget.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant_widgets/no_data_view.dart';
import 'package:restaurant/themes/app_fonts.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/themes/common_ui.dart';
import 'package:restaurant/themes/responsive.dart';
import 'package:restaurant/utils/dark_theme_provider.dart';

import '../controllers/your_subscription_controller.dart';

class YourSubscriptionView extends GetView<YourSubscriptionController> {
  const YourSubscriptionView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return GetX(
      init: YourSubscriptionController(),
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
            appBar: UiInterface.customAppBar(context, themeChange, "",
                backgroundColor: Colors.transparent),
            body: Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextCustom(
                    title: "Your Subscription".tr,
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
                        "View your current subscription plan, included features, and expiration details."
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
                          : controller.subscriptionHistory.isEmpty
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 150),
                                  child: NoDataView(
                                      themeChange: themeChange,
                                      title:
                                          "No Purchased Subscription Available"
                                              .tr),
                                )
                              : ListView.builder(
                                  shrinkWrap: true,
                                  physics: NeverScrollableScrollPhysics(),
                                  itemCount:
                                      controller.subscriptionHistory.length,
                                  itemBuilder: (context, index) {
                                    SubscriptionHistoryModel
                                        subscriptionHistory =
                                        controller.subscriptionHistory[index];
                                    return Container(
                                      margin: EdgeInsets.only(bottom: 16),
                                      padding: EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                          color: themeChange.isDarkTheme()
                                              ? AppThemeData.grey1000
                                              : AppThemeData.grey100,
                                          borderRadius:
                                              BorderRadius.circular(12)),
                                      child: Column(
                                        children: [
                                          Row(
                                            children: [
                                              NetworkImageWidget(
                                                imageUrl: subscriptionHistory
                                                    .subscriptionPlan!.image
                                                    .toString(),
                                                height: 32,
                                                width: 32,
                                                borderRadius: 50,
                                              ),
                                              spaceW(width: 10),
                                              TextCustom(
                                                title: subscriptionHistory
                                                    .subscriptionPlan!.title
                                                    .toString(),
                                                fontSize: 18,
                                                fontFamily: FontFamily.medium,
                                                color: themeChange.isDarkTheme()
                                                    ? AppThemeData.grey50
                                                    : AppThemeData.grey1000,
                                              ),
                                              Spacer(),
                                              Container(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 8, vertical: 4),
                                                decoration: BoxDecoration(
                                                    color: (subscriptionHistory
                                                                    .expireDate ==
                                                                null ||
                                                            subscriptionHistory
                                                                .expireDate!
                                                                .toDate()
                                                                .isAfter(
                                                                    DateTime
                                                                        .now()))
                                                        ? themeChange
                                                                .isDarkTheme()
                                                            ? AppThemeData
                                                                .success500
                                                            : AppThemeData
                                                                .success50
                                                        : themeChange
                                                                .isDarkTheme()
                                                            ? AppThemeData
                                                                .danger500
                                                            : AppThemeData
                                                                .danger50,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8)),
                                                child: TextCustom(
                                                  title: (subscriptionHistory
                                                                  .expireDate ==
                                                              null ||
                                                          subscriptionHistory
                                                              .expireDate!
                                                              .toDate()
                                                              .isAfter(DateTime
                                                                  .now()))
                                                      ? "Active".tr
                                                      : "Expired".tr,
                                                  fontSize: 12,
                                                  fontFamily: FontFamily.medium,
                                                  color: (subscriptionHistory
                                                                  .expireDate ==
                                                              null ||
                                                          subscriptionHistory
                                                              .expireDate!
                                                              .toDate()
                                                              .isAfter(DateTime
                                                                  .now()))
                                                      ? AppThemeData.success300
                                                      : AppThemeData.danger300,
                                                ),
                                              )
                                            ],
                                          ),
                                          Divider(
                                            color: themeChange.isDarkTheme()
                                                ? AppThemeData.grey800
                                                : AppThemeData.grey300,
                                          ),
                                          subscriptionFeatureRow(
                                              themeChange: themeChange,
                                              title: "Validity".tr,
                                              value: (subscriptionHistory
                                                              .subscriptionPlan!
                                                              .expireDays ==
                                                          null ||
                                                      subscriptionHistory
                                                              .subscriptionPlan!
                                                              .expireDays ==
                                                          "-1")
                                                  ? "Unlimited Days".tr
                                                  : "${subscriptionHistory.subscriptionPlan!.expireDays} Days"),
                                          spaceH(height: 2),
                                          subscriptionFeatureRow(
                                              themeChange: themeChange,
                                              title: "Price".tr,
                                              value: (subscriptionHistory
                                                              .subscriptionPlan!
                                                              .type ==
                                                          "free" &&
                                                      (subscriptionHistory
                                                                  .subscriptionPlan!
                                                                  .price ==
                                                              null ||
                                                          subscriptionHistory
                                                              .subscriptionPlan!
                                                              .price!
                                                              .isEmpty ||
                                                          subscriptionHistory
                                                                  .subscriptionPlan!
                                                                  .price ==
                                                              "0"))
                                                  ? "Free".tr
                                                  : Constant.amountShow(
                                                      amount:
                                                          subscriptionHistory
                                                              .subscriptionPlan!
                                                              .price)),
                                          spaceH(height: 2),
                                          subscriptionFeatureRow(
                                              themeChange: themeChange,
                                              title: "Purchase Date".tr,
                                              value: Constant
                                                  .timestampToDateWithTime(
                                                      subscriptionHistory
                                                          .createdAt!)),
                                          spaceH(height: 2),
                                          subscriptionFeatureRow(
                                              themeChange: themeChange,
                                              title: "Expire Date".tr,
                                              value: subscriptionHistory
                                                          .expireDate !=
                                                      null
                                                  ? Constant
                                                      .timestampToDateWithTime(
                                                          subscriptionHistory
                                                              .expireDate!)
                                                  : 'Unlimited'.tr),
                                          if (subscriptionHistory
                                                  .subscriptionPlan!.type !=
                                              "free") ...[
                                            Divider(
                                              color: themeChange.isDarkTheme()
                                                  ? AppThemeData.grey800
                                                  : AppThemeData.grey300,
                                            ),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                TextCustom(
                                                  title: "Payment Type".tr,
                                                  fontSize: 14,
                                                  fontFamily:
                                                      FontFamily.regular,
                                                  color: themeChange
                                                          .isDarkTheme()
                                                      ? AppThemeData.grey500
                                                      : AppThemeData.grey600,
                                                ),
                                                spaceW(width: 12),
                                                Row(
                                                  children: [
                                                    Icon(
                                                        Icons
                                                            .receipt_long_outlined,
                                                        size: 22,
                                                        color: themeChange
                                                                .isDarkTheme()
                                                            ? AppThemeData
                                                                .grey300
                                                            : AppThemeData
                                                                .grey700),
                                                    spaceW(width: 10),
                                                    TextCustom(
                                                      title: subscriptionHistory
                                                          .paymentType
                                                          .toString(),
                                                      fontSize: 14,
                                                      fontFamily:
                                                          FontFamily.medium,
                                                      color: themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData
                                                              .primaryWhite
                                                          : AppThemeData
                                                              .primaryBlack,
                                                    ),
                                                  ],
                                                )
                                              ],
                                            )
                                          ]
                                        ],
                                      ),
                                    );
                                  },
                                ),
                    ),
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

Row subscriptionFeatureRow(
    {required themeChange, required String title, required String value}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      TextCustom(
        title: title.tr,
        fontSize: 14,
        fontFamily: FontFamily.regular,
        color: themeChange.isDarkTheme()
            ? AppThemeData.grey500
            : AppThemeData.grey600,
      ),
      spaceW(width: 12),
      TextCustom(
        title: value,
        fontSize: 14,
        fontFamily: FontFamily.medium,
        color: themeChange.isDarkTheme()
            ? AppThemeData.primaryWhite
            : AppThemeData.primaryBlack,
      ),
    ],
  );
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:get/get.dart';

import 'package:provider/provider.dart';
import 'package:restaurant/app/models/review_model.dart';
import 'package:restaurant/app/models/user_model.dart';
import 'package:restaurant/app/widget/global_widgets.dart';
import 'package:restaurant/app/widget/network_image_widget.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant_widgets/no_data_view.dart';
import 'package:restaurant/constant_widgets/star_rating.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/themes/responsive.dart' as responsive_ui;
import 'package:restaurant/utils/dark_theme_provider.dart';
import 'package:restaurant/utils/fire_store_utils.dart';

import '../../../../themes/app_fonts.dart';
import '../controllers/review_screen_controller.dart';

class ReviewScreenView extends GetView<ReviewScreenController> {
  const ReviewScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
        init: ReviewScreenController(),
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
                ),
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextCustom(
                        title: "Customer Reviews".tr,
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
                            "See what customers are saying about food, taste, and overall dining experience."
                                .tr,
                        fontSize: 16,
                        maxLine: 2,
                        color: themeChange.isDarkTheme()
                            ? AppThemeData.grey400
                            : AppThemeData.grey600,
                        fontFamily: FontFamily.regular,
                        textAlign: TextAlign.start,
                      ),
                      spaceH(height: 22),
                      Expanded(
                        child: controller.isLoading.value
                            ? Constant.loader()
                            : controller.reviewList.isEmpty
                                ? NoDataView(
                                    themeChange: themeChange,
                                    title: "No Available Customer Review".tr)
                                : SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        ListView.builder(
                                            shrinkWrap: true,
                                            controller:
                                                controller.scrollController,
                                            itemCount: controller
                                                        .reviewList.length >
                                                    controller
                                                        .visibleItemCount.value
                                                ? controller
                                                    .visibleItemCount.value
                                                : controller.reviewList.length,
                                            itemBuilder: (context, index) {
                                              ReviewModel reviewModel =
                                                  controller.reviewList[index];
                                              return Column(
                                                children: [
                                                  Container(
                                                    padding: EdgeInsets.all(16),
                                                    margin: EdgeInsets.only(
                                                        bottom: 16),
                                                    decoration: BoxDecoration(
                                                        color: themeChange
                                                                .isDarkTheme()
                                                            ? AppThemeData
                                                                .grey1000
                                                            : AppThemeData
                                                                .grey100,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(12)),
                                                    child: Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        FutureBuilder(
                                                            future: FireStoreUtils
                                                                .getCustomerUserProfile(
                                                                    reviewModel
                                                                        .customerId
                                                                        .toString()),
                                                            builder: (context,
                                                                snapshot) {
                                                              if (snapshot
                                                                      .connectionState ==
                                                                  ConnectionState
                                                                      .waiting) {
                                                                return Center(
                                                                  child: Constant
                                                                      .loader(),
                                                                );
                                                              }
                                                              if (!snapshot
                                                                      .hasData ||
                                                                  snapshot.data ==
                                                                      null) {
                                                                return Container();
                                                              }
                                                              UserModel
                                                                  customerModel =
                                                                  snapshot.data ??
                                                                      UserModel();
                                                              return NetworkImageWidget(
                                                                imageUrl: customerModel
                                                                    .profilePic
                                                                    .toString(),
                                                                isProfile: true,
                                                                height: 48,
                                                                width: 48,
                                                                borderRadius:
                                                                    50,
                                                              );
                                                            }),
                                                        SizedBox(
                                                          width: 12,
                                                        ),
                                                        Expanded(
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              FutureBuilder(
                                                                  future: FireStoreUtils.getCustomerUserProfile(
                                                                      reviewModel
                                                                          .customerId
                                                                          .toString()),
                                                                  builder: (context,
                                                                      snapshot) {
                                                                    if (snapshot
                                                                            .connectionState ==
                                                                        ConnectionState
                                                                            .waiting) {
                                                                      return Center(
                                                                        child: Constant
                                                                            .loader(),
                                                                      );
                                                                    }
                                                                    if (!snapshot
                                                                            .hasData ||
                                                                        snapshot.data ==
                                                                            null) {
                                                                      return Container();
                                                                    }
                                                                    UserModel
                                                                        customerModel =
                                                                        snapshot.data ??
                                                                            UserModel();
                                                                    return TextCustom(
                                                                      title: customerModel
                                                                          .fullNameString(),
                                                                      fontSize:
                                                                          14,
                                                                      maxLine:
                                                                          1,
                                                                      fontFamily:
                                                                          FontFamily
                                                                              .bold,
                                                                      color: themeChange.isDarkTheme()
                                                                          ? AppThemeData
                                                                              .grey100
                                                                          : AppThemeData
                                                                              .grey900,
                                                                    );
                                                                  }),
                                                              SizedBox(
                                                                height: 4,
                                                              ),
                                                              StarRating(
                                                                onRatingChanged:
                                                                    (rating) {},
                                                                color: AppThemeData
                                                                    .ratingBarColor,
                                                                starCount: 5,
                                                                rating: reviewModel
                                                                            .rating !=
                                                                        null
                                                                    ? double.tryParse(reviewModel
                                                                            .rating
                                                                            .toString()) ??
                                                                        0.0
                                                                    : 0.0,
                                                              ),
                                                              TextCustom(
                                                                title: reviewModel
                                                                    .comment
                                                                    .toString(),
                                                                fontSize: 12,
                                                                maxLine: 2,
                                                                textAlign:
                                                                    TextAlign
                                                                        .start,
                                                                fontFamily:
                                                                    FontFamily
                                                                        .regular,
                                                                color: themeChange.isDarkTheme()
                                                                    ? AppThemeData
                                                                        .grey400
                                                                    : AppThemeData
                                                                        .grey600,
                                                              ),
                                                            ],
                                                          ),
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                  if (index ==
                                                          controller
                                                                  .visibleItemCount
                                                                  .value -
                                                              1 &&
                                                      controller
                                                              .visibleItemCount
                                                              .value <
                                                          controller.reviewList
                                                              .length)
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              10),
                                                      child: Center(
                                                          child: Constant
                                                              .loader()),
                                                    ),
                                                ],
                                              );
                                            }),
                                      ],
                                    ),
                                  ),
                      ),
                    ],
                  ),
                )),
          );
        });
  }
}

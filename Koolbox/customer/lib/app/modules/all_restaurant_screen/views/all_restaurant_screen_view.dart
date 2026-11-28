// ignore_for_file: deprecated_member_use, depend_on_referenced_packages
import 'package:customer/app/models/vendor_model.dart';
import 'package:customer/app/modules/all_restaurant_screen/controllers/all_restaurant_screen_controller.dart';
import 'package:customer/app/modules/restaurant_detail_screen/views/restaurant_detail_screen_view.dart';
import 'package:customer/app/widget/global_widgets.dart';
import 'package:customer/app/widget/network_image_widget.dart';
import 'package:customer/app/widget/search_field.dart';
import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant_widgets/login_dialog.dart';
import 'package:customer/constant_widgets/no_data_view.dart';
import 'package:customer/constant_widgets/round_shape_button.dart';
import 'package:customer/constant_widgets/top_widget.dart';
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

class AllRestaurantScreenView extends GetView<AllRestaurantScreenController> {
  const AllRestaurantScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<AllRestaurantScreenController>(
        init: AllRestaurantScreenController(),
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
                  showCartButton: true,
                  controller: controller),
              body: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: buildTopWidget(
                        context,
                        "All Restaurants".tr,
                        "Explore a world of flavors with our diverse selection of top-rated restaurants."
                            .tr,
                      ),
                    ),
                    spaceH(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SearchField(
                        hintText: "Search Restaurants".tr,
                        controller: controller.searchController.value,
                        onChanged: (value) {
                          controller.searchRestaurant(value);
                        },
                        onPress: () {},
                      ),
                    ),
                    spaceH(height: 24),
                    Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: SizedBox(
                        height: 45,
                        child: ListView(
                          shrinkWrap: true,
                          scrollDirection: Axis.horizontal,
                          children: [
                            RoundShapeButton(
                              title: "All".tr,
                              borderRadius: 50,
                              buttonColor: controller.selectedType.value == 0
                                  ? AppThemeData.secondary300
                                  : themeChange.isDarkTheme()
                                      ? AppThemeData.grey800
                                      : AppThemeData.grey200,
                              buttonTextColor:
                                  controller.selectedType.value == 0
                                      ? AppThemeData.primaryWhite
                                      : themeChange.isDarkTheme()
                                          ? AppThemeData.grey400
                                          : AppThemeData.grey600,
                              onTap: () {
                                controller.selectedType.value = 0;
                              },
                              size: Size(70, 38),
                              textSize: 14,
                            ),
                            spaceW(width: 8),
                            RoundShapeButton(
                              title: "Veg".tr,
                              borderRadius: 50,
                              buttonColor: controller.selectedType.value == 1
                                  ? AppThemeData.secondary300
                                  : themeChange.isDarkTheme()
                                      ? AppThemeData.grey800
                                      : AppThemeData.grey200,
                              buttonTextColor:
                                  controller.selectedType.value == 1
                                      ? AppThemeData.primaryWhite
                                      : themeChange.isDarkTheme()
                                          ? AppThemeData.grey400
                                          : AppThemeData.grey600,
                              onTap: () {
                                controller.selectedType.value = 1;
                              },
                              size: Size(80, 38),
                              textSize: 14,
                            ),
                            spaceW(width: 8),
                            RoundShapeButton(
                              title: "Non Veg".tr,
                              borderRadius: 50,
                              buttonColor: controller.selectedType.value == 2
                                  ? AppThemeData.secondary300
                                  : themeChange.isDarkTheme()
                                      ? AppThemeData.grey800
                                      : AppThemeData.grey200,
                              buttonTextColor:
                                  controller.selectedType.value == 2
                                      ? AppThemeData.primaryWhite
                                      : themeChange.isDarkTheme()
                                          ? AppThemeData.grey400
                                          : AppThemeData.grey600,
                              onTap: () {
                                controller.selectedType.value = 2;
                              },
                              size: Size(120, 38),
                              textSize: 14,
                            ),
                            spaceW(width: 8),
                            RoundShapeButton(
                              title: "Top Rated".tr,
                              borderRadius: 50,
                              buttonColor: controller.selectedType.value == 3
                                  ? AppThemeData.secondary300
                                  : themeChange.isDarkTheme()
                                      ? AppThemeData.grey800
                                      : AppThemeData.grey200,
                              buttonTextColor:
                                  controller.selectedType.value == 3
                                      ? AppThemeData.primaryWhite
                                      : themeChange.isDarkTheme()
                                          ? AppThemeData.grey400
                                          : AppThemeData.grey600,
                              onTap: () {
                                controller.selectedType.value = 3;
                              },
                              size: Size(130, 38),
                              textSize: 14,
                            ),
                            spaceW(width: 16),
                          ],
                        ),
                      ),
                    ),
                    spaceH(height: 18),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: RefreshIndicator(
                          onRefresh: () async {
                            controller.getData();
                          },
                          child: Obx(() {
                            if (controller.isLoading.value) {
                              return Constant.loader();
                            }
                            List<VendorModel> restaurantList;
                            if (controller.selectedType.value == 0) {
                              restaurantList =
                                  controller.searchText.value.isEmpty
                                      ? controller.allRestaurantList
                                      : controller.filteredAllRestaurantList;
                            } else if (controller.selectedType.value == 1) {
                              restaurantList =
                                  controller.searchText.value.isEmpty
                                      ? controller.vegRestaurantList
                                      : controller.filteredVegRestaurantList;
                            } else if (controller.selectedType.value == 2) {
                              restaurantList =
                                  controller.searchText.value.isEmpty
                                      ? controller.nonVegRestaurantList
                                      : controller.filteredNonVegRestaurantList;
                            } else {
                              restaurantList = controller
                                      .searchText.value.isEmpty
                                  ? controller.topRatedRestaurantList
                                  : controller.filteredTopRatedRestaurantList;
                            }
                            if (restaurantList.isEmpty) {
                              return NoDataView(
                                  themeChange: themeChange,
                                  title: "No Restaurant Found..".tr);
                            }
                            return ListView.builder(
                              itemCount: restaurantList.length,
                              physics: const AlwaysScrollableScrollPhysics(),
                              itemBuilder: (context, index) {
                                VendorModel restaurant = restaurantList[index];
                                bool isLiked = restaurant.likedUser?.contains(
                                        FireStoreUtils.getCurrentUid()) ??
                                    false;
                                bool isOpen =
                                    Constant.isRestaurantOpen(restaurant);
                                if (restaurant.isOnline != true) {
                                  return const SizedBox();
                                }
                                return Padding(
                                  padding: paddingEdgeInsets(
                                      horizontal: 0, vertical: 8),
                                  child: Stack(
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          Get.to(
                                              const RestaurantDetailScreenView(),
                                              arguments: {
                                                "restaurantModel": restaurant
                                              });
                                        },
                                        child: Row(
                                          children: [
                                            Stack(
                                              children: [
                                                if (isOpen)
                                                  ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10),
                                                    child: NetworkImageWidget(
                                                      imageUrl: (restaurant
                                                                      .logoImage
                                                                      ?.isNotEmpty ==
                                                                  true
                                                              ? restaurant
                                                                  .logoImage
                                                              : restaurant
                                                                  .coverImage)
                                                          .toString(),
                                                      width: 104,
                                                      height: 116,
                                                      borderRadius: 10,
                                                      fit: BoxFit.cover,
                                                    ),
                                                  )
                                                else
                                                  ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10),
                                                    child: ColorFiltered(
                                                      colorFilter:
                                                          const ColorFilter
                                                              .matrix(<double>[
                                                        0.2126,
                                                        0.7152,
                                                        0.0722,
                                                        0,
                                                        0,
                                                        0.2126,
                                                        0.7152,
                                                        0.0722,
                                                        0,
                                                        0,
                                                        0.2126,
                                                        0.7152,
                                                        0.0722,
                                                        0,
                                                        0,
                                                        0,
                                                        0,
                                                        0,
                                                        1,
                                                        0
                                                      ]),
                                                      child: NetworkImageWidget(
                                                        imageUrl: (restaurant
                                                                        .logoImage
                                                                        ?.isNotEmpty ==
                                                                    true
                                                                ? restaurant
                                                                    .logoImage
                                                                : restaurant
                                                                    .coverImage)
                                                            .toString(),
                                                        width: 104,
                                                        height: 116,
                                                        borderRadius: 10,
                                                        fit: BoxFit.cover,
                                                      ),
                                                    ),
                                                  ),
                                                if (!isOpen)
                                                  ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10),
                                                    child: Container(
                                                      width: 104,
                                                      height: 116,
                                                      color: Colors.black
                                                          .withOpacity(0.45),
                                                      child: Center(
                                                        child: Transform.rotate(
                                                          angle: -0.30,
                                                          child: Image.asset(
                                                            "assets/icons/ic_close.png",
                                                            width: 70,
                                                            height: 70,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            spaceW(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  spaceH(height: 6),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            right: 16),
                                                    child: TextCustom(
                                                      title: restaurant
                                                          .vendorName
                                                          .toString(),
                                                      fontSize: 16,
                                                      fontFamily:
                                                          FontFamily.medium,
                                                      color: themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData.grey50
                                                          : AppThemeData
                                                              .grey1000,
                                                    ),
                                                  ),
                                                  Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      SvgPicture.asset(
                                                        "assets/icons/ic_location.svg",
                                                        height: 14,
                                                        width: 11,
                                                        color: themeChange
                                                                .isDarkTheme()
                                                            ? AppThemeData
                                                                .grey50
                                                            : AppThemeData
                                                                .grey1000,
                                                      ),
                                                      spaceW(width: 4),
                                                      Expanded(
                                                        child: TextCustom(
                                                          title: restaurant
                                                              .address!.address
                                                              .toString(),
                                                          fontSize: 12,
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
                                                  TextCustom(
                                                    title: restaurant
                                                        .cuisineName
                                                        .toString(),
                                                    fontSize: 12,
                                                    fontFamily:
                                                        FontFamily.regular,
                                                    color: themeChange
                                                            .isDarkTheme()
                                                        ? AppThemeData.grey50
                                                        : AppThemeData.grey1000,
                                                  ),
                                                  Row(
                                                    children: [
                                                      SvgPicture.asset(
                                                        "assets/icons/ic_star.svg",
                                                        height: 18,
                                                        width: 18,
                                                      ),
                                                      spaceW(width: 4),
                                                      TextCustom(
                                                        title: Constant
                                                            .calculateReview(
                                                          Constant.safeParse(
                                                              restaurant
                                                                  .reviewSum),
                                                          Constant.safeParse(
                                                              restaurant
                                                                  .reviewCount),
                                                        ).toStringAsFixed(1),
                                                        fontSize: 14,
                                                        fontFamily:
                                                            FontFamily.regular,
                                                        color: themeChange
                                                                .isDarkTheme()
                                                            ? AppThemeData
                                                                .grey50
                                                            : AppThemeData
                                                                .grey1000,
                                                      ),
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 6),
                                                        child: TextCustom(
                                                          title: "|",
                                                          color: themeChange
                                                                  .isDarkTheme()
                                                              ? AppThemeData
                                                                  .grey600
                                                              : AppThemeData
                                                                  .grey400,
                                                        ),
                                                      ),
                                                      TextCustom(
                                                        title:
                                                            "${Constant.calculateDistance(Constant.currentLocation.value!.location!.latitude!, Constant.currentLocation.value!.location!.longitude!, restaurant.address!.location!.latitude!, restaurant.address!.location!.longitude!)} ${Constant.restaurantDistanceType.toLowerCase() == 'miles' ? 'Miles' : 'Km'}",
                                                        fontSize: 14,
                                                        fontFamily:
                                                            FontFamily.light,
                                                        color: themeChange
                                                                .isDarkTheme()
                                                            ? AppThemeData
                                                                .grey400
                                                            : AppThemeData
                                                                .grey600,
                                                      ),
                                                    ],
                                                  ),
                                                  Row(
                                                    children: [
                                                      if (!isOpen)
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .only(top: 2),
                                                          child: Builder(
                                                            builder: (_) {
                                                              String
                                                                  nextOpening =
                                                                  Constant.getNextOpeningTime(
                                                                      restaurant);
                                                              String
                                                                  displayText =
                                                                  nextOpening ==
                                                                          "N/A"
                                                                      ? "Currently closed"
                                                                          .tr
                                                                      : "opens_at"
                                                                          .trParams({
                                                                          "time":
                                                                              nextOpening
                                                                        });
                                                              return TextCustom(
                                                                  title:
                                                                      displayText,
                                                                  fontSize: 12,
                                                                  fontFamily:
                                                                      FontFamily
                                                                          .regular,
                                                                  color: AppThemeData
                                                                      .danger200);
                                                            },
                                                          ),
                                                        ),
                                                    ],
                                                  )
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Positioned(
                                          top: 0,
                                          right: 0,
                                          child: GestureDetector(
                                            onTap: () async {
                                              if (FireStoreUtils
                                                      .getCurrentUid() !=
                                                  null) {
                                                if (isOpen) {
                                                  if (isLiked) {
                                                    restaurant.likedUser!
                                                        .remove(FireStoreUtils
                                                            .getCurrentUid());
                                                  } else {
                                                    restaurant.likedUser!.add(
                                                        FireStoreUtils
                                                            .getCurrentUid());
                                                  }
                                                  await FireStoreUtils
                                                      .updateRestaurant(
                                                          restaurant);
                                                  if (controller
                                                          .selectedType.value ==
                                                      0) {
                                                    controller.allRestaurantList
                                                        .refresh();
                                                  } else if (controller
                                                          .selectedType.value ==
                                                      1) {
                                                    controller.vegRestaurantList
                                                        .refresh();
                                                  } else if (controller
                                                          .selectedType.value ==
                                                      2) {
                                                    controller
                                                        .nonVegRestaurantList
                                                        .refresh();
                                                  }
                                                } else {
                                                  return;
                                                }
                                              } else {
                                                showDialog(
                                                    context: context,
                                                    builder: (context) {
                                                      return Dialog(
                                                        child: LoginDialog(),
                                                      );
                                                    });
                                              }
                                            },
                                            child: isLiked
                                                ? SvgPicture.asset(
                                                    "assets/icons/ic_fill_favourite.svg")
                                                : SvgPicture.asset(
                                                    "assets/icons/ic_favorite.svg"),
                                          ))
                                    ],
                                  ),
                                );
                              },
                            );
                          }),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
          );
        });
  }
}

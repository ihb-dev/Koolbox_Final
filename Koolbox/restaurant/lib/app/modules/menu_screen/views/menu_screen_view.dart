// ignore_for_file: deprecated_member_use, depend_on_referenced_packages

import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/app/models/category_model.dart';
import 'package:restaurant/app/models/product_model.dart';
import 'package:restaurant/app/modules/add_menu_item_screen/views/add_menu_item_screen_view.dart';
import 'package:restaurant/app/modules/import_admin_product/views/import_admin_product_view.dart';
import 'package:restaurant/app/modules/menu_screen/controllers/menu_screen_controller.dart';
import 'package:restaurant/app/modules/menu_screen/views/bulk_apply_tax_screen.dart';
import 'package:restaurant/app/modules/menu_screen/views/search_menu_items.dart';
import 'package:restaurant/app/modules/my_wallet/views/my_wallet_view.dart';
import 'package:restaurant/app/modules/notification_screen/views/notification_screen_view.dart';
import 'package:restaurant/app/widget/global_widgets.dart';
import 'package:restaurant/app/widget/network_image_widget.dart';
import 'package:restaurant/app/widget/search_field.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant/show_toast_dialogue.dart';
import 'package:restaurant/constant_widgets/custom_dialog_box.dart';
import 'package:restaurant/constant_widgets/no_menu_items_view.dart';
import 'package:restaurant/extension/string_extensions.dart';
import 'package:restaurant/themes/app_fonts.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/themes/responsive.dart';
import 'package:restaurant/utils/dark_theme_provider.dart';

class MenuScreenView extends StatelessWidget {
  const MenuScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder<MenuScreenController>(
        init: MenuScreenController(),
        builder: (controller) {
          return Obx(
            () => Container(
              width: Responsive.width(100, context),
              height: Responsive.height(100, context),
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                      stops: const [0.1, 0.3],
                      colors: themeChange.isDarkTheme()
                          ? [Color(0xff180202), Color(0xff1C1C22)]
                          : [Color(0xffFDE7E7), Color(0xffFAFAFA)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter)),
              child: Scaffold(
                backgroundColor: Colors.transparent,
                appBar: AppBar(
                  backgroundColor: Colors.transparent,
                  systemOverlayStyle: const SystemUiOverlayStyle(
                    statusBarColor: Colors.transparent,
                    statusBarIconBrightness: Brightness.dark,
                    statusBarBrightness: Brightness.light,
                  ),
                  title: Row(
                    children: [
                      SizedBox(
                        height: 28,
                        width: 28,
                        child: SvgPicture.asset(
                          "assets/images/logo.svg",
                          color: AppThemeData.primary300,
                        ),
                      ),
                      spaceW(),
                      TextCustom(
                        title: Constant.appName.value,
                        fontSize: 20,
                        color: AppThemeData.primary300,
                        fontFamily: FontFamily.bold,
                      ),
                    ],
                  ),
                  actions: [
                    // Bulk-apply tax — only visible when admin has enabled
                    // product-wise tax mode. Opens the dedicated selection
                    // screen without touching the existing menu layout.
                    if (Constant.taxMode == 'product_wise') ...[
                      GestureDetector(
                        onTap: () {
                          Get.to(() => BulkApplyTaxScreen());
                        },
                        child: Container(
                          height: 36,
                          width: 36,
                          decoration: BoxDecoration(
                              color: themeChange.isDarkTheme()
                                  ? AppThemeData.grey900
                                  : AppThemeData.grey100,
                              shape: BoxShape.circle),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Icon(
                              Icons.sell_outlined,
                              size: 20,
                              color: themeChange.isDarkTheme()
                                  ? AppThemeData.grey200
                                  : AppThemeData.grey800,
                            ),
                          ),
                        ),
                      ),
                      spaceW(),
                    ],
                    GestureDetector(
                      onTap: () {
                        Get.to(() => MyWalletView());
                      },
                      child: Container(
                        height: 36,
                        width: 36,
                        decoration: BoxDecoration(
                            color: themeChange.isDarkTheme()
                                ? AppThemeData.grey900
                                : AppThemeData.grey100,
                            shape: BoxShape.circle),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: SvgPicture.asset(
                            "assets/icons/ic_wallet.svg",
                            color: themeChange.isDarkTheme()
                                ? AppThemeData.grey200
                                : AppThemeData.grey800,
                          ),
                        ),
                      ),
                    ),
                    spaceW(),
                    GestureDetector(
                      onTap: () {
                        Get.to(() => NotificationScreenView());
                      },
                      child: Container(
                        height: 36,
                        width: 36,
                        decoration: BoxDecoration(
                            color: themeChange.isDarkTheme()
                                ? AppThemeData.grey900
                                : AppThemeData.grey100,
                            shape: BoxShape.circle),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: SvgPicture.asset(
                            "assets/icons/ic_bell.svg",
                            color: themeChange.isDarkTheme()
                                ? AppThemeData.grey200
                                : AppThemeData.grey800,
                          ),
                        ),
                      ),
                    ),
                    spaceW()
                  ],
                ),
                body: controller.isLoading.value
                    ? Constant.loader()
                    : controller.productList.isEmpty
                        ? NoMenuItemsView(
                            themeChange: themeChange,
                            onAddPressed: () => _handleAddMenuItem(
                                context, themeChange, controller),
                          )
                        : Obx(
                            () => SingleChildScrollView(
                              child: Padding(
                                padding: paddingEdgeInsets(),
                                child: Column(
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        Get.to(() => SearchMenuItems());
                                      },
                                      child: IgnorePointer(
                                        ignoring: true,
                                        child: SearchField(
                                          controller:
                                              controller.notUseController.value,
                                          onChanged: () {},
                                          readOnly: true,
                                        ),
                                      ),
                                    ),
                                    spaceH(height: 16),
                                    SizedBox(
                                      height: 38,
                                      child: ListView.builder(
                                        scrollDirection: Axis.horizontal,
                                        physics:
                                            AlwaysScrollableScrollPhysics(),
                                        itemCount:
                                            controller.categoryList.length,
                                        itemBuilder: (context, index) {
                                          CategoryModel categoryModel =
                                              controller.categoryList[index];

                                          int productCount = categoryModel.id ==
                                                  'all'
                                              ? controller.allProductList.length
                                              : controller.categoryProductCount[
                                                      categoryModel.id] ??
                                                  0;
                                          return GestureDetector(
                                            onTap: () {
                                              controller.selectedCategory
                                                  .value = categoryModel;
                                              controller.isSubCategoryLoading
                                                  .value = true;

                                              if (categoryModel.id == 'all') {
                                                controller.productList.value =
                                                    controller.allProductList;
                                                controller.isSubCategoryLoading
                                                    .value = false;
                                              } else {
                                                controller.getSubCategory(
                                                    categoryModel.id
                                                        .toString());
                                              }
                                            },
                                            child: Obx(
                                              () => Container(
                                                margin:
                                                    EdgeInsets.only(right: 8),
                                                decoration: BoxDecoration(
                                                    color: controller
                                                                .selectedCategory
                                                                .value ==
                                                            controller
                                                                    .categoryList[
                                                                index]
                                                        ? AppThemeData
                                                            .secondary300
                                                        : themeChange
                                                                .isDarkTheme()
                                                            ? AppThemeData
                                                                .grey800
                                                            : AppThemeData
                                                                .grey200,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            30)),
                                                padding: paddingEdgeInsets(
                                                    horizontal: 16,
                                                    vertical: 8),
                                                child: Center(
                                                  child: TextCustom(
                                                    title:
                                                        "${controller.categoryList[index].categoryName.toString()} ($productCount)",
                                                    color: controller
                                                                .selectedCategory
                                                                .value ==
                                                            controller
                                                                    .categoryList[
                                                                index]
                                                        ? AppThemeData.grey50
                                                        : themeChange
                                                                .isDarkTheme()
                                                            ? AppThemeData
                                                                .grey400
                                                            : AppThemeData
                                                                .grey600,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    spaceH(height: 16),
                                    Obx(() {
                                      if (controller
                                              .selectedCategory.value.id ==
                                          'all') {
                                        return controller.productList.isEmpty
                                            ? Center(
                                                child: TextCustom(
                                                    title:
                                                        "No Available Products"
                                                            .tr))
                                            : ListView.builder(
                                                shrinkWrap: true,
                                                itemCount: controller
                                                    .productList.length,
                                                physics:
                                                    NeverScrollableScrollPhysics(),
                                                itemBuilder: (context, index) {
                                                  ProductModel product =
                                                      controller
                                                          .productList[index];
                                                  return Padding(
                                                    padding: paddingEdgeInsets(
                                                        horizontal: 0,
                                                        vertical: 8),
                                                    child: FittedBox(
                                                      child: Row(
                                                        children: [
                                                          Stack(
                                                            children: [
                                                              NetworkImageWidget(
                                                                imageUrl: product
                                                                    .productImage
                                                                    .toString(),
                                                                width: 140,
                                                                height: 162,
                                                                borderRadius:
                                                                    10,
                                                                fit: BoxFit
                                                                    .cover,
                                                              ),
                                                              Positioned(
                                                                left: 2,
                                                                child:
                                                                    Container(
                                                                  margin: paddingEdgeInsets(
                                                                      horizontal:
                                                                          8,
                                                                      vertical:
                                                                          8),
                                                                  padding: paddingEdgeInsets(
                                                                      horizontal:
                                                                          8,
                                                                      vertical:
                                                                          4),
                                                                  decoration: BoxDecoration(
                                                                      color: themeChange
                                                                              .isDarkTheme()
                                                                          ? AppThemeData.grey900.withOpacity(
                                                                              0.8)
                                                                          : AppThemeData.grey100.withOpacity(
                                                                              0.8),
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              5)),
                                                                  child:
                                                                      ConstrainedBox(
                                                                    constraints:
                                                                        BoxConstraints(
                                                                      maxWidth:
                                                                          100,
                                                                    ),
                                                                    child:
                                                                        TextCustom(
                                                                      title: product
                                                                          .itemTag
                                                                          .toString(),
                                                                      color: AppThemeData
                                                                          .getRandomColor(),
                                                                      fontSize:
                                                                          12,
                                                                      maxLine:
                                                                          1,
                                                                      textAlign:
                                                                          TextAlign
                                                                              .start,
                                                                      fontFamily:
                                                                          FontFamily
                                                                              .bold,
                                                                    ),
                                                                  ),
                                                                ),
                                                              )
                                                            ],
                                                          ),
                                                          spaceW(width: 12),
                                                          Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              SizedBox(
                                                                width: 206,
                                                                child: Row(
                                                                  children: [
                                                                    Constant.showFoodType(
                                                                        name: product
                                                                            .foodType
                                                                            .toString()),
                                                                    Spacer(),
                                                                    GestureDetector(
                                                                      onTap:
                                                                          () async {
                                                                        bool? result = await Get.to(
                                                                            () =>
                                                                                AddMenuItemsScreenView(),
                                                                            arguments: {
                                                                              'productModelId': product.id
                                                                            });
                                                                        if (result !=
                                                                                null &&
                                                                            result ==
                                                                                true) {
                                                                          controller
                                                                              .getData();
                                                                        }
                                                                      },
                                                                      child: SvgPicture
                                                                          .asset(
                                                                        "assets/icons/ic_edit_2.svg",
                                                                        color: AppThemeData
                                                                            .secondary300,
                                                                      ),
                                                                    ),
                                                                    spaceW(
                                                                        width:
                                                                            12),
                                                                    GestureDetector(
                                                                      onTap:
                                                                          () {
                                                                        showDialog(
                                                                            context:
                                                                                context,
                                                                            builder:
                                                                                (BuildContext context) {
                                                                              return CustomDialogBox(
                                                                                img: Image.asset(
                                                                                  "assets/animation/am_delete.gif",
                                                                                  height: 64,
                                                                                  width: 64,
                                                                                ),
                                                                                themeChange: themeChange,
                                                                                title: "Delete Item".tr,
                                                                                descriptions: "Are you sure you want to delete this item from the menu?".tr,
                                                                                positiveString: "Yes".tr,
                                                                                negativeString: "No".tr,
                                                                                positiveClick: () async {
                                                                                  Navigator.pop(context);
                                                                                  controller.removeItem(product.id.toString());
                                                                                },
                                                                                negativeClick: () {
                                                                                  Navigator.pop(context);
                                                                                },
                                                                                positiveButtonColor: AppThemeData.danger300,
                                                                                negativeButtonColor: themeChange.isDarkTheme() ? AppThemeData.grey1000 : AppThemeData.grey50,
                                                                                positiveButtonTextColor: themeChange.isDarkTheme() ? AppThemeData.grey1000 : AppThemeData.grey50,
                                                                                negativeButtonTextColor: themeChange.isDarkTheme() ? AppThemeData.grey100 : AppThemeData.grey900,
                                                                                negativeButtonBorderColor: themeChange.isDarkTheme() ? AppThemeData.grey600 : AppThemeData.grey400,
                                                                              );
                                                                            });
                                                                      },
                                                                      child: SvgPicture
                                                                          .asset(
                                                                        "assets/icons/ic_delete.svg",
                                                                        color: AppThemeData
                                                                            .danger300,
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                              TextCustom(
                                                                title: product
                                                                    .productName
                                                                    .toString(),
                                                                fontSize: 16,
                                                                fontFamily:
                                                                    FontFamily
                                                                        .medium,
                                                                color: themeChange
                                                                        .isDarkTheme()
                                                                    ? AppThemeData
                                                                        .grey50
                                                                    : AppThemeData
                                                                        .grey1000,
                                                              ),
                                                              TextCustom(
                                                                title: Constant
                                                                    .amountShow(
                                                                        amount: product
                                                                            .price
                                                                            .toString()),
                                                                fontSize: 16,
                                                                fontFamily:
                                                                    FontFamily
                                                                        .bold,
                                                                color: themeChange
                                                                        .isDarkTheme()
                                                                    ? AppThemeData
                                                                        .grey50
                                                                    : AppThemeData
                                                                        .grey1000,
                                                              ),
                                                              SizedBox(
                                                                width: 206,
                                                                child:
                                                                    TextCustom(
                                                                  title: product
                                                                      .description
                                                                      .toString(),
                                                                  maxLine: 1,
                                                                  textAlign:
                                                                      TextAlign
                                                                          .start,
                                                                  textOverflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                  color: themeChange.isDarkTheme()
                                                                      ? AppThemeData
                                                                          .grey400
                                                                      : AppThemeData
                                                                          .grey600,
                                                                ),
                                                              ),
                                                              spaceH(height: 8),
                                                              SizedBox(
                                                                width: 206,
                                                                child: Row(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .spaceBetween,
                                                                  children: [
                                                                    Row(
                                                                      children: [
                                                                        SvgPicture.asset(
                                                                            "assets/icons/ic_star.svg"),
                                                                        spaceW(
                                                                            width:
                                                                                4),
                                                                        TextCustom(
                                                                          title: Constant
                                                                              .calculateProductReview(
                                                                            Constant.safeProductParse(product.reviewSum),
                                                                            Constant.safeProductParse(product.reviewCount),
                                                                          ).toStringAsFixed(
                                                                              1),
                                                                          fontSize:
                                                                              14,
                                                                          fontFamily:
                                                                              FontFamily.regular,
                                                                          color: themeChange.isDarkTheme()
                                                                              ? AppThemeData.grey50
                                                                              : AppThemeData.grey1000,
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    // spaceW(width: 20),
                                                                    Row(
                                                                      children: [
                                                                        TextCustom(
                                                                          title:
                                                                              "In Stock".tr,
                                                                          fontSize:
                                                                              16,
                                                                          color: themeChange.isDarkTheme()
                                                                              ? AppThemeData.grey300
                                                                              : AppThemeData.grey700,
                                                                        ),
                                                                        spaceW(
                                                                            width:
                                                                                8),
                                                                        SizedBox(
                                                                          height:
                                                                              26,
                                                                          child:
                                                                              FittedBox(
                                                                            child:
                                                                                CupertinoSwitch(
                                                                              activeTrackColor: AppThemeData.primary300,
                                                                              value: product.inStock!,
                                                                              onChanged: (value) {
                                                                                int activeProducts = controller.productList.where((product) => product.inStock == true).length;
                                                                                log("===> Active Products :: $activeProducts");
                                                                                int productLimit = Constant.ownerModel!.subscriptionPlan!.totalProducts.toInt();
                                                                                log("===> Product Limit :: $productLimit");
                                                                                if (Constant.isSubscriptionEnable == true) {
                                                                                  if (value == true) {
                                                                                    if (Constant.ownerModel!.subscriptionPlanId != null && Constant.ownerModel!.subscriptionPlanId!.isNotEmpty) {
                                                                                      if (activeProducts >= productLimit && Constant.ownerModel!.subscriptionPlan!.totalProducts != "-1") {
                                                                                        showDialog(
                                                                                            context: context,
                                                                                            builder: (context) {
                                                                                              return SubscriptionAlertDialog(
                                                                                                title: "You have reached your product limit. Upgrade your plan to enable more products.".tr,
                                                                                                themeChange: themeChange,
                                                                                              );
                                                                                            });
                                                                                        return;
                                                                                      } else if (Constant.ownerModel!.subscriptionExpiryDate != null && Constant.ownerModel!.subscriptionExpiryDate!.toDate().isBefore(DateTime.now())) {
                                                                                        showDialog(
                                                                                            context: context,
                                                                                            builder: (context) {
                                                                                              return SubscriptionAlertDialog(
                                                                                                title: "Your subscription has expired. Renew your plan to enable products.".tr,
                                                                                                themeChange: themeChange,
                                                                                              );
                                                                                            });
                                                                                        return;
                                                                                      }
                                                                                    }
                                                                                  }
                                                                                }

                                                                                product.inStock = value;
                                                                                controller.productList[index].inStock = value;
                                                                                controller.update();
                                                                                controller.updateProduct(product);
                                                                              },
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ],
                                                                ),
                                                              )
                                                            ],
                                                          )
                                                        ],
                                                      ),
                                                    ),
                                                  );
                                                },
                                              );
                                      } else {
                                        return controller
                                                .isSubCategoryLoading.value
                                            ? Constant.loader()
                                            : controller.subCategoryList.isEmpty
                                                ? Center(
                                                    child: Container(
                                                        margin: EdgeInsets.only(
                                                            top: 50),
                                                        child: TextCustom(
                                                            title:
                                                                "No Available Menu Items"
                                                                    .tr)))
                                                : ListView.builder(
                                                    shrinkWrap: true,
                                                    itemCount: controller
                                                        .subCategoryList.length,
                                                    scrollDirection:
                                                        Axis.vertical,
                                                    physics:
                                                        NeverScrollableScrollPhysics(),
                                                    itemBuilder:
                                                        (context, index) {
                                                      final subCategory =
                                                          controller
                                                                  .subCategoryList[
                                                              index];
                                                      final products = controller
                                                          .allProductList
                                                          .where((product) =>
                                                              product
                                                                  .subCategoryId ==
                                                              subCategory.id)
                                                          .toList();
                                                      return ListTileTheme(
                                                        minLeadingWidth: 20,
                                                        child: Theme(
                                                          data: ThemeData().copyWith(
                                                              dividerColor: Colors
                                                                  .transparent),
                                                          child: ExpansionTile(
                                                            initiallyExpanded: controller
                                                                        .isOpen
                                                                        .length >
                                                                    index &&
                                                                controller
                                                                        .isOpen[
                                                                    index],
                                                            onExpansionChanged:
                                                                (value) {
                                                              if (index <
                                                                  controller
                                                                      .isOpen
                                                                      .length) {
                                                                controller.isOpen[
                                                                        index] =
                                                                    value;
                                                              } else {
                                                                controller
                                                                    .selectedSubCategory
                                                                    .value = controller
                                                                        .subCategoryList[
                                                                    index];
                                                                controller
                                                                    .filterProductList();
                                                              }
                                                            },
                                                            tilePadding:
                                                                paddingEdgeInsets(
                                                                    horizontal:
                                                                        0,
                                                                    vertical:
                                                                        0),
                                                            minTileHeight: 8,
                                                            title: Align(
                                                              alignment: Alignment
                                                                  .centerLeft,
                                                              child: TextCustom(
                                                                title: subCategory
                                                                        .subCategoryName!
                                                                        .capitalizeFirst ??
                                                                    '',
                                                                fontSize: 16,
                                                                fontFamily:
                                                                    FontFamily
                                                                        .medium,
                                                              ),
                                                            ),
                                                            children: [
                                                              ListView.builder(
                                                                itemCount:
                                                                    products
                                                                        .length,
                                                                shrinkWrap:
                                                                    true,
                                                                physics:
                                                                    NeverScrollableScrollPhysics(),
                                                                scrollDirection:
                                                                    Axis.vertical,
                                                                itemBuilder:
                                                                    (context,
                                                                        productIndex) {
                                                                  ProductModel
                                                                      product =
                                                                      products[
                                                                          productIndex];
                                                                  if (product
                                                                          .subCategoryId ==
                                                                      controller
                                                                          .subCategoryList[
                                                                              index]
                                                                          .id) {
                                                                    return Padding(
                                                                      padding: paddingEdgeInsets(
                                                                          horizontal:
                                                                              0,
                                                                          vertical:
                                                                              8),
                                                                      child:
                                                                          FittedBox(
                                                                        child:
                                                                            Row(
                                                                          children: [
                                                                            Stack(
                                                                              children: [
                                                                                NetworkImageWidget(
                                                                                  imageUrl: product.productImage.toString(),
                                                                                  width: 140,
                                                                                  height: 162,
                                                                                  borderRadius: 10,
                                                                                  fit: BoxFit.cover,
                                                                                ),
                                                                                Positioned(
                                                                                  left: 2,
                                                                                  child: Container(
                                                                                    margin: paddingEdgeInsets(horizontal: 8, vertical: 8),
                                                                                    padding: paddingEdgeInsets(horizontal: 8, vertical: 4),
                                                                                    decoration: BoxDecoration(color: themeChange.isDarkTheme() ? AppThemeData.grey900.withOpacity(0.8) : AppThemeData.grey100.withOpacity(0.8), borderRadius: BorderRadius.circular(5)),
                                                                                    child: ConstrainedBox(
                                                                                      constraints: BoxConstraints(
                                                                                        maxWidth: 100,
                                                                                      ),
                                                                                      child: TextCustom(
                                                                                        title: product.itemTag.toString(),
                                                                                        color: AppThemeData.getRandomColor(),
                                                                                        fontSize: 12,
                                                                                        maxLine: 1,
                                                                                        textAlign: TextAlign.start,
                                                                                        fontFamily: FontFamily.bold,
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                )
                                                                              ],
                                                                            ),
                                                                            spaceW(width: 12),
                                                                            Column(
                                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                                              children: [
                                                                                SizedBox(
                                                                                  width: 206,
                                                                                  child: Row(
                                                                                    children: [
                                                                                      Constant.showFoodType(name: product.foodType.toString()),
                                                                                      Spacer(),
                                                                                      GestureDetector(
                                                                                        onTap: () async {
                                                                                          bool result = await Get.to(() => AddMenuItemsScreenView(), arguments: {
                                                                                            'productModelId': product.id
                                                                                          });
                                                                                          if (result == true) {
                                                                                            controller.getData();
                                                                                          }
                                                                                        },
                                                                                        child: SvgPicture.asset(
                                                                                          "assets/icons/ic_edit_2.svg",
                                                                                          color: AppThemeData.secondary300,
                                                                                        ),
                                                                                      ),
                                                                                      spaceW(width: 12),
                                                                                      GestureDetector(
                                                                                        onTap: () {
                                                                                          showDialog(
                                                                                              context: context,
                                                                                              builder: (BuildContext context) {
                                                                                                return CustomDialogBox(
                                                                                                  img: Image.asset(
                                                                                                    "assets/animation/am_delete.gif",
                                                                                                    height: 64,
                                                                                                    width: 64,
                                                                                                  ),
                                                                                                  themeChange: themeChange,
                                                                                                  title: "Delete Item".tr,
                                                                                                  descriptions: "Are you sure you want to delete this item from the menu?".tr,
                                                                                                  positiveString: "Yes".tr,
                                                                                                  negativeString: "No".tr,
                                                                                                  positiveClick: () async {
                                                                                                    controller.removeItem(product.id.toString());
                                                                                                  },
                                                                                                  negativeClick: () {
                                                                                                    Navigator.pop(context);
                                                                                                  },
                                                                                                  positiveButtonColor: AppThemeData.danger300,
                                                                                                  negativeButtonColor: themeChange.isDarkTheme() ? AppThemeData.grey1000 : AppThemeData.grey50,
                                                                                                  positiveButtonTextColor: themeChange.isDarkTheme() ? AppThemeData.grey1000 : AppThemeData.grey50,
                                                                                                  negativeButtonTextColor: themeChange.isDarkTheme() ? AppThemeData.grey100 : AppThemeData.grey900,
                                                                                                  negativeButtonBorderColor: themeChange.isDarkTheme() ? AppThemeData.grey600 : AppThemeData.grey400,
                                                                                                );
                                                                                              });
                                                                                        },
                                                                                        child: SvgPicture.asset(
                                                                                          "assets/icons/ic_delete.svg",
                                                                                          color: AppThemeData.danger300,
                                                                                        ),
                                                                                      ),
                                                                                    ],
                                                                                  ),
                                                                                ),
                                                                                TextCustom(
                                                                                  title: product.productName.toString(),
                                                                                  fontSize: 16,
                                                                                  fontFamily: FontFamily.medium,
                                                                                  color: themeChange.isDarkTheme() ? AppThemeData.grey50 : AppThemeData.grey1000,
                                                                                ),
                                                                                TextCustom(
                                                                                  title: Constant.amountShow(amount: product.price.toString()),
                                                                                  fontSize: 16,
                                                                                  fontFamily: FontFamily.bold,
                                                                                  color: themeChange.isDarkTheme() ? AppThemeData.grey50 : AppThemeData.grey1000,
                                                                                ),
                                                                                SizedBox(
                                                                                  width: 206,
                                                                                  child: TextCustom(
                                                                                    title: product.description.toString(),
                                                                                    maxLine: 1,
                                                                                    textAlign: TextAlign.start,
                                                                                    textOverflow: TextOverflow.ellipsis,
                                                                                    color: themeChange.isDarkTheme() ? AppThemeData.grey400 : AppThemeData.grey600,
                                                                                  ),
                                                                                ),
                                                                                spaceH(height: 8),
                                                                                SizedBox(
                                                                                  width: 206,
                                                                                  child: Row(
                                                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                    children: [
                                                                                      Row(
                                                                                        children: [
                                                                                          SvgPicture.asset("assets/icons/ic_star.svg"),
                                                                                          spaceW(width: 4),
                                                                                          TextCustom(
                                                                                            title: Constant.calculateProductReview(
                                                                                              Constant.safeProductParse(product.reviewSum),
                                                                                              Constant.safeProductParse(product.reviewCount),
                                                                                            ).toStringAsFixed(1),
                                                                                            fontSize: 14,
                                                                                            fontFamily: FontFamily.regular,
                                                                                            color: themeChange.isDarkTheme() ? AppThemeData.grey50 : AppThemeData.grey1000,
                                                                                          ),
                                                                                        ],
                                                                                      ),
                                                                                      spaceW(width: 20),
                                                                                      Row(
                                                                                        children: [
                                                                                          TextCustom(
                                                                                            title: "In Stock".tr,
                                                                                            fontSize: 16,
                                                                                            color: themeChange.isDarkTheme() ? AppThemeData.grey300 : AppThemeData.grey700,
                                                                                          ),
                                                                                          SizedBox(
                                                                                            height: 26,
                                                                                            child: FittedBox(
                                                                                              child: CupertinoSwitch(
                                                                                                activeTrackColor: AppThemeData.primary300,
                                                                                                value: product.inStock!,
                                                                                                onChanged: (value) {
                                                                                                  int activeProducts = controller.productList.where((product) => product.inStock == true).length;
                                                                                                  log("===> Active Products :: $activeProducts");
                                                                                                  int productLimit = Constant.ownerModel!.subscriptionPlan!.totalProducts.toInt();
                                                                                                  log("===> Product Limit :: $productLimit");
                                                                                                  if (Constant.isSubscriptionEnable == true) {
                                                                                                    if (value == true) {
                                                                                                      if (Constant.ownerModel!.subscriptionPlanId != null && Constant.ownerModel!.subscriptionPlanId!.isNotEmpty) {
                                                                                                        if (activeProducts >= productLimit && Constant.ownerModel!.subscriptionPlan!.totalProducts != "-1") {
                                                                                                          showDialog(
                                                                                                              context: context,
                                                                                                              builder: (context) {
                                                                                                                return SubscriptionAlertDialog(
                                                                                                                  title: "You have reached your product limit. Upgrade your plan to enable more products.".tr,
                                                                                                                  themeChange: themeChange,
                                                                                                                );
                                                                                                              });
                                                                                                          return;
                                                                                                        } else if (Constant.ownerModel!.subscriptionExpiryDate != null && Constant.ownerModel!.subscriptionExpiryDate!.toDate().isBefore(DateTime.now())) {
                                                                                                          showDialog(
                                                                                                              context: context,
                                                                                                              builder: (context) {
                                                                                                                return SubscriptionAlertDialog(
                                                                                                                  title: "Your subscription has expired. Renew your plan to enable products.".tr,
                                                                                                                  themeChange: themeChange,
                                                                                                                );
                                                                                                              });
                                                                                                          return;
                                                                                                        }
                                                                                                      }
                                                                                                    }
                                                                                                  }

                                                                                                  product.inStock = value;
                                                                                                  controller.productList[index].inStock = value;
                                                                                                  controller.update();
                                                                                                  controller.updateProduct(product);
                                                                                                },
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ],
                                                                                      ),
                                                                                    ],
                                                                                  ),
                                                                                )
                                                                              ],
                                                                            )
                                                                          ],
                                                                        ),
                                                                      ),
                                                                    );
                                                                  }
                                                                  return Container();
                                                                },
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      );
                                                    },
                                                  );
                                      }
                                    })
                                  ],
                                ),
                              ),
                            ),
                          ),
                floatingActionButton: FloatingActionButton(
                  onPressed: () =>
                      _handleAddMenuItem(context, themeChange, controller),
                  child: Icon(Icons.add),
                ),
              ),
            ),
          );
        });
  }
}

/// Shared handler for the "+" FAB and the "Add Menu Items" CTA inside
/// [NoMenuItemsView]. Runs the subscription gate, restaurant-exists
/// check, then opens [_showAddItemOptions]. Kept here so any future
/// gating change applies to both entry points automatically.
Future<void> _handleAddMenuItem(
  BuildContext context,
  DarkThemeProvider themeChange,
  MenuScreenController controller,
) async {
  if (Constant.isSubscriptionEnable == true) {
    if (Constant.ownerModel!.subscriptionPlanId != null &&
        Constant.ownerModel!.subscriptionPlanId!.isNotEmpty) {
      if (int.parse(Constant.ownerModel!.remainingProducts ?? "0") <= 0 &&
          Constant.ownerModel!.remainingProducts != "-1") {
        showDialog(
            context: context,
            builder: (context) {
              return SubscriptionAlertDialog(
                title:
                    "Your product limit has been reached. Please upgrade your subscription plan to add more products."
                        .tr,
                themeChange: themeChange,
              );
            });
        return;
      } else if (Constant.ownerModel!.subscriptionExpiryDate != null &&
          Constant.ownerModel!.subscriptionExpiryDate!
              .toDate()
              .isBefore(DateTime.now())) {
        showDialog(
            context: context,
            builder: (context) {
              return SubscriptionAlertDialog(
                title:
                    "Your subscription plan has expired. Please renew your plan to continue."
                        .tr,
                themeChange: themeChange,
              );
            });
        return;
      }
    }
  }

  if (Constant.ownerModel!.vendorId != null &&
      Constant.ownerModel!.vendorId!.isNotEmpty) {
    await _showAddItemOptions(context, themeChange, controller);
  } else {
    ShowToastDialog.toast(
        "Please add your restaurant first before adding menu items.".tr);
  }
}

/// Bottom sheet offering two paths for adding a menu item.
Future<void> _showAddItemOptions(
  BuildContext context,
  DarkThemeProvider themeChange,
  MenuScreenController controller,
) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      final bg = themeChange.isDarkTheme()
          ? AppThemeData.grey900
          : AppThemeData.grey50;
      return Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppThemeData.grey400,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            spaceH(height: 16),
            TextCustom(
              title: "Add Menu Item".tr,
              fontFamily: FontFamily.bold,
              fontSize: 18,
            ),
            spaceH(height: 4),
            TextCustom(
              title: "How would you like to add this item?".tr,
              fontSize: 13,
              color: AppThemeData.grey500,
            ),
            spaceH(height: 20),
            _AddItemOption(
              themeChange: themeChange,
              icon: Icons.add_circle_outline,
              title: "Create New Product".tr,
              subtitle: "Start from scratch and fill in every field.".tr,
              onTap: () async {
                Navigator.pop(sheetContext);
                final result = await Get.to(() => AddMenuItemsScreenView());
                if (result == true) {
                  controller.getData();
                }
              },
            ),
            spaceH(height: 12),
            _AddItemOption(
              themeChange: themeChange,
              icon: Icons.download_outlined,
              title: "Import from Admin Products".tr,
              subtitle: "Select one or more from the curated admin catalog.".tr,
              onTap: () async {
                Navigator.pop(sheetContext);
                final result =
                    await Get.to(() => ImportAdminProductView());
                if (result == true) {
                  controller.getData();
                }
              },
            ),
          ],
        ),
      );
    },
  );
}

class _AddItemOption extends StatelessWidget {
  final DarkThemeProvider themeChange;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _AddItemOption({
    required this.themeChange,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = themeChange.isDarkTheme()
        ? AppThemeData.grey1000
        : AppThemeData.grey100;
    final borderColor =
        themeChange.isDarkTheme() ? AppThemeData.grey800 : AppThemeData.grey400;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppThemeData.primary300.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppThemeData.primary300, size: 22),
            ),
            spaceW(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextCustom(
                      title: title, fontFamily: FontFamily.bold, fontSize: 15),
                  spaceH(height: 2),
                  TextCustom(
                    title: subtitle,
                    fontSize: 12,
                    color: AppThemeData.grey500,
                    maxLine: 2,
                    textAlign: TextAlign.start,
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppThemeData.grey500),
          ],
        ),
      ),
    );
  }
}

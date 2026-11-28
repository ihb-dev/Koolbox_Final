// ignore_for_file: deprecated_member_use, use_build_context_synchronously, depend_on_referenced_packages
import 'dart:convert';
import 'dart:developer';

import 'package:customer/app/models/cart_model.dart';
import 'package:customer/app/models/coupon_model.dart';
import 'package:customer/app/models/product_model.dart';
import 'package:customer/app/models/tax_model.dart';
import 'package:customer/app/models/variation_model.dart';
import 'package:customer/app/modules/coupon_screen/views/coupon_screen_view.dart';
import 'package:customer/app/modules/my_cart/controllers/my_cart_controller.dart';
import 'package:customer/app/modules/my_cart/views/widget/payment_method.dart';
import 'package:customer/app/modules/order_detail_screen/views/widgets/price_row_view.dart';
import 'package:customer/app/modules/restaurant_detail_screen/controllers/restaurant_detail_screen_controller.dart';
import 'package:customer/app/modules/restaurant_detail_screen/views/restaurant_detail_screen_view.dart';
import 'package:customer/app/modules/select_address/views/select_address_view.dart';
import 'package:customer/app/widget/global_widgets.dart';
import 'package:customer/app/widget/network_image_widget.dart';
import 'package:customer/app/widget/text_field_widget.dart';
import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/payment_method_code.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/constant_widgets/container_custom.dart';
import 'package:customer/constant_widgets/dashed_line.dart';
import 'package:customer/constant_widgets/round_shape_button.dart';
import 'package:customer/constant_widgets/top_widget.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/themes/common_ui.dart';
import 'package:customer/themes/responsive.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:get/get.dart';

import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../themes/screen_size.dart';

class MyCartView extends GetView {
  const MyCartView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<MyCartController>(
        init: MyCartController(),
        builder: (controller) {
          return Container(
            width: Responsive.width(100, context),
            height: Responsive.height(100, context),
            decoration: BoxDecoration(
                gradient: LinearGradient(
                    stops: const [0.1, 0.3],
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
                  backgroundColor: Colors.transparent),
              body: RefreshIndicator(
                onRefresh: () async {
                  controller.getData();
                },
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: buildTopWidget(
                                context,
                                "My Cart".tr,
                                "Review your selections and customize your order before completing your purchase."
                                    .tr)),
                        spaceH(height: 32),
                        controller.isLoading.value
                            ? Constant.loader()
                            : (controller.cartItems.isEmpty)
                                ? Constant.showEmptyView(context,
                                    message: "Your Cart is Empty".tr)
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16),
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
                                                  title: "Item Details".tr,
                                                  fontSize: 16,
                                                  fontFamily: FontFamily.medium,
                                                  color: themeChange
                                                          .isDarkTheme()
                                                      ? AppThemeData.grey50
                                                      : AppThemeData.grey1000,
                                                ),
                                                GestureDetector(
                                                  onTap: () {
                                                    Get.to(
                                                        () =>
                                                            RestaurantDetailScreenView(),
                                                        arguments: {
                                                          "restaurantModel":
                                                              controller
                                                                  .restaurantModel
                                                                  .value
                                                        });
                                                  },
                                                  child: TextCustom(
                                                    title: "Add Items".tr,
                                                    fontSize: 14,
                                                    fontFamily:
                                                        FontFamily.medium,
                                                    color: AppThemeData.info400,
                                                    isUnderLine: true,
                                                  ),
                                                )
                                              ],
                                            ),
                                            spaceH(height: 8),
                                            ContainerCustom(
                                              child: ListView.builder(
                                                  shrinkWrap: true,
                                                  itemCount: controller
                                                      .cartItems.length,
                                                  physics:
                                                      const NeverScrollableScrollPhysics(),
                                                  itemBuilder:
                                                      (context, index) {
                                                    CartModel cartModel =
                                                        controller
                                                            .cartItems[index];
                                                    return Column(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Row(
                                                          children: [
                                                            FutureBuilder(
                                                                future: FireStoreUtils
                                                                    .getProductByProductId(cartModel
                                                                        .productId
                                                                        .toString()),
                                                                builder: (context,
                                                                    snapshot) {
                                                                  if (!snapshot
                                                                      .hasData) {
                                                                    return Container();
                                                                  }
                                                                  ProductModel?
                                                                      product =
                                                                      snapshot.data ??
                                                                          ProductModel();
                                                                  return SvgPicture
                                                                      .asset(
                                                                    "assets/icons/ic_food_type.svg",
                                                                    height: 16,
                                                                    width: 16,
                                                                    color: product.foodType ==
                                                                            "Veg"
                                                                        ? themeChange.isDarkTheme()
                                                                            ? AppThemeData.success200
                                                                            : AppThemeData.success400
                                                                        : themeChange.isDarkTheme()
                                                                            ? AppThemeData.danger200
                                                                            : AppThemeData.danger400,
                                                                  );
                                                                }),
                                                            spaceW(width: 4),
                                                            Expanded(
                                                              child: TextCustom(
                                                                title: cartModel
                                                                    .productName
                                                                    .toString(),
                                                                fontSize: 16,
                                                                textAlign:
                                                                    TextAlign
                                                                        .start,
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
                                                            ),
                                                            spaceW(width: 12),
                                                            Column(
                                                              children: [
                                                                TextCustom(
                                                                  title: Constant.amountShow(
                                                                      amount: (cartModel
                                                                          .totalAmount
                                                                          .toString())),
                                                                  fontSize: 16,
                                                                  fontFamily:
                                                                      FontFamily
                                                                          .medium,
                                                                  color: themeChange.isDarkTheme()
                                                                      ? AppThemeData
                                                                          .grey50
                                                                      : AppThemeData
                                                                          .grey1000,
                                                                ),
                                                              ],
                                                            ),
                                                          ],
                                                        ),
                                                        if (cartModel
                                                                    .variation !=
                                                                null &&
                                                            cartModel.variation!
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
                                                                    top: 6),
                                                            child: RichText(
                                                              text: TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                      text:
                                                                          "${cartModel.variation?.name ?? ''}: ",
                                                                      style: TextStyle(
                                                                          fontSize:
                                                                              14,
                                                                          fontFamily: FontFamily
                                                                              .light,
                                                                          color: themeChange.isDarkTheme()
                                                                              ? AppThemeData.grey400
                                                                              : AppThemeData.grey600)),
                                                                  TextSpan(
                                                                    text: cartModel
                                                                            .variation
                                                                            ?.optionList
                                                                            ?.map((e) =>
                                                                                e.name ??
                                                                                '')
                                                                            .join(", ") ??
                                                                        '',
                                                                    style:
                                                                        TextStyle(
                                                                      fontSize:
                                                                          14,
                                                                      fontFamily:
                                                                          FontFamily
                                                                              .regular,
                                                                      color: themeChange.isDarkTheme()
                                                                          ? AppThemeData
                                                                              .grey50
                                                                          : AppThemeData
                                                                              .grey1000,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              maxLines: 2,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                            ),
                                                          ),
                                                        if (cartModel.addOns !=
                                                                null &&
                                                            cartModel.addOns!
                                                                .isNotEmpty)
                                                          RichText(
                                                            text: TextSpan(
                                                              children: [
                                                                TextSpan(
                                                                    text:
                                                                        "Addons : "
                                                                            .tr,
                                                                    style: TextStyle(
                                                                        fontSize:
                                                                            14,
                                                                        fontFamily:
                                                                            FontFamily
                                                                                .light,
                                                                        color: themeChange.isDarkTheme()
                                                                            ? AppThemeData.grey400
                                                                            : AppThemeData.grey600)),
                                                                TextSpan(
                                                                  text: cartModel
                                                                      .addOns!
                                                                      .map((e) => e[
                                                                          'name'])
                                                                      .join(
                                                                          ", "),
                                                                  style:
                                                                      TextStyle(
                                                                    fontSize:
                                                                        14,
                                                                    fontFamily:
                                                                        FontFamily
                                                                            .regular,
                                                                    color: themeChange.isDarkTheme()
                                                                        ? AppThemeData
                                                                            .grey50
                                                                        : AppThemeData
                                                                            .grey1000,
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                            maxLines: 2,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                        // Per-item tax breakdown — shown only in product-wise mode when
                                                        // the product has taxes attached. Format: "Taxes: GST (5%), Service (2)".
                                                        if (Constant.taxMode ==
                                                                'product_wise' &&
                                                            cartModel.taxes !=
                                                                null &&
                                                            cartModel.taxes!
                                                                .isNotEmpty)
                                                          Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .only(
                                                                    top: 4),
                                                            child: RichText(
                                                              text: TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                      text: "Taxes : "
                                                                          .tr,
                                                                      style: TextStyle(
                                                                          fontSize:
                                                                              14,
                                                                          fontFamily: FontFamily
                                                                              .light,
                                                                          color: themeChange.isDarkTheme()
                                                                              ? AppThemeData.grey400
                                                                              : AppThemeData.grey600)),
                                                                  TextSpan(
                                                                    text: cartModel
                                                                        .taxes!
                                                                        .map((t) => t.isFix ==
                                                                                true
                                                                            ? "${t.name ?? ''} (${t.value ?? '0'})"
                                                                            : "${t.name ?? ''} (${t.value ?? '0'}%)")
                                                                        .join(
                                                                            ", "),
                                                                    style:
                                                                        TextStyle(
                                                                      fontSize:
                                                                          14,
                                                                      fontFamily:
                                                                          FontFamily
                                                                              .regular,
                                                                      color: themeChange.isDarkTheme()
                                                                          ? AppThemeData
                                                                              .grey50
                                                                          : AppThemeData
                                                                              .grey1000,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              maxLines: 3,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                            ),
                                                          ),
                                                        spaceH(height: 10),
                                                        Row(
                                                          children: [
                                                            InkWell(
                                                              onTap: () {
                                                                if (cartModel
                                                                            .quantity !=
                                                                        null &&
                                                                    cartModel
                                                                            .quantity! >
                                                                        1) {
                                                                  controller.updateQuantity(
                                                                      cartModel,
                                                                      cartModel
                                                                              .quantity! -
                                                                          1);
                                                                } else {
                                                                  log("Product Id: ${cartModel.productId}");
                                                                  controller
                                                                      .removeItem(
                                                                          cartModel);
                                                                  ShowToastDialog
                                                                      .showToast(
                                                                          "Item removed from cart."
                                                                              .tr);
                                                                }
                                                              },
                                                              child: Container(
                                                                height: 28,
                                                                width: 28,
                                                                decoration: BoxDecoration(
                                                                    shape: BoxShape
                                                                        .circle,
                                                                    border: Border.all(
                                                                        color: AppThemeData
                                                                            .orange300)),
                                                                child: Center(
                                                                    child: SvgPicture
                                                                        .asset(
                                                                            "assets/icons/ic_minus.svg")),
                                                              ),
                                                            ),
                                                            Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                      horizontal:
                                                                          10),
                                                              child: TextCustom(
                                                                title:
                                                                    "${cartModel.quantity}",
                                                                fontSize: 16,
                                                                fontFamily:
                                                                    FontFamily
                                                                        .medium,
                                                                color: AppThemeData
                                                                    .orange300,
                                                              ),
                                                            ),
                                                            InkWell(
                                                              onTap: () async {
                                                                ProductModel?
                                                                    product =
                                                                    await FireStoreUtils.getProductByProductId(cartModel
                                                                        .productId
                                                                        .toString());
                                                                if (int.parse(cartModel
                                                                        .quantity
                                                                        .toString()) >=
                                                                    int.parse(product!
                                                                        .maxQuantity
                                                                        .toString())) {
                                                                  ShowToastDialog
                                                                      .showToast(
                                                                          "you can only add 5 Items.."
                                                                              .tr);
                                                                } else {
                                                                  controller.updateQuantity(
                                                                      cartModel,
                                                                      cartModel
                                                                              .quantity! +
                                                                          1);
                                                                }
                                                              },
                                                              child: Container(
                                                                height: 28,
                                                                width: 28,
                                                                decoration: BoxDecoration(
                                                                    shape: BoxShape
                                                                        .circle,
                                                                    border: Border.all(
                                                                        color: AppThemeData
                                                                            .orange300)),
                                                                child: Center(
                                                                    child: SvgPicture
                                                                        .asset(
                                                                            "assets/icons/ic_add.svg")),
                                                              ),
                                                            ),
                                                            const Spacer(),
                                                            if (cartModel
                                                                    .variation !=
                                                                null)
                                                              GestureDetector(
                                                                onTap:
                                                                    () async {
                                                                  final RestaurantDetailScreenController
                                                                      restaurantDetailController =
                                                                      Get.put(
                                                                          RestaurantDetailScreenController());
                                                                  ProductModel?
                                                                      product =
                                                                      await FireStoreUtils.getProductByProductId(cartModel
                                                                          .productId
                                                                          .toString());
                                                                  if (product !=
                                                                      null) {
                                                                    showModalBottomSheet(
                                                                        context:
                                                                            context,
                                                                        isScrollControlled:
                                                                            true,
                                                                        backgroundColor: themeChange.isDarkTheme()
                                                                            ? AppThemeData
                                                                                .grey1000
                                                                            : AppThemeData
                                                                                .grey50,
                                                                        builder:
                                                                            (context) {
                                                                          return AddonsBottomSheet(
                                                                            productModel:
                                                                                product,
                                                                            detailController:
                                                                                restaurantDetailController,
                                                                            cartModel:
                                                                                cartModel,
                                                                            isEditing:
                                                                                true,
                                                                            onTap:
                                                                                () async {
                                                                              CartModel newCartModel = CartModel(
                                                                                  productId: product.id,
                                                                                  productName: product.productName,
                                                                                  customerId: FireStoreUtils.getCurrentUid(),
                                                                                  vendorId: product.vendorId,
                                                                                  itemPrice: restaurantDetailController.calculateItemPrice(productModel: product),
                                                                                  totalAmount: restaurantDetailController.calculateItemTotal(productModel: product),
                                                                                  quantity: restaurantDetailController.quantity.value,
                                                                                  addOns: restaurantDetailController.selectedAddons,
                                                                                  variation: VariationModel(
                                                                                    name: restaurantDetailController.selectedVariationName.value.name,
                                                                                    optionList: [
                                                                                      restaurantDetailController.selectedOption.value
                                                                                    ],
                                                                                    inStock: restaurantDetailController.selectedVariationName.value.inStock,
                                                                                  ),
                                                                                  preparationTime: product.preparationTime,
                                                                                  taxes: Constant.taxMode == 'product_wise' ? product.taxes : null);

                                                                              try {
                                                                                await controller.cartDatabaseHelper.updateCartItem(oldCart: cartModel, newCart: newCartModel);
                                                                                Get.back();
                                                                                controller.getData();
                                                                                ShowToastDialog.showToast("Item updated successfully.".tr);
                                                                              } catch (e) {
                                                                                ShowToastDialog.showToast("Failed to update Item.".tr);
                                                                              }
                                                                            },
                                                                          );
                                                                        });
                                                                  } else {
                                                                    ShowToastDialog.showToast(
                                                                        "Product details unavailable."
                                                                            .tr);
                                                                  }
                                                                },
                                                                child:
                                                                    SvgPicture
                                                                        .asset(
                                                                  "assets/icons/ic_edit_2.svg",
                                                                  height: 22,
                                                                ),
                                                              ),
                                                            spaceW(width: 12),
                                                            GestureDetector(
                                                              onTap: () {
                                                                controller
                                                                    .removeItem(
                                                                        cartModel);
                                                                ShowToastDialog
                                                                    .showToast(
                                                                        "Item removed from cart."
                                                                            .tr);
                                                              },
                                                              child: SvgPicture
                                                                  .asset(
                                                                "assets/icons/ic_delete.svg",
                                                                height: 22,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                        if (index !=
                                                            controller.cartItems
                                                                    .length -
                                                                1)
                                                          Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                                    vertical:
                                                                        12),
                                                            child: Divider(
                                                              color: themeChange
                                                                      .isDarkTheme()
                                                                  ? AppThemeData
                                                                      .grey700
                                                                  : AppThemeData
                                                                      .grey300,
                                                            ),
                                                          ),
                                                      ],
                                                    );
                                                  }),
                                            ),
                                          ],
                                        ),
                                      ),
                                      spaceH(height: 4),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16),
                                        child: TextFieldWidget(
                                          title: "Add Cooking Request".tr,
                                          controller: controller
                                              .cookingInstruction.value,
                                          onPress: () {},
                                          hintText: '',
                                        ),
                                      ),
                                      spaceH(height: 24),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 16),
                                            child: TextCustom(
                                              title: "People also order".tr,
                                              fontSize: 16,
                                              fontFamily: FontFamily.medium,
                                              color: themeChange.isDarkTheme()
                                                  ? AppThemeData.grey50
                                                  : AppThemeData.grey1000,
                                            ),
                                          ),
                                          spaceH(height: 8),
                                          SizedBox(
                                            height: 181,
                                            child: ListView.builder(
                                                shrinkWrap: true,
                                                itemCount: controller
                                                    .productList.length,
                                                scrollDirection:
                                                    Axis.horizontal,
                                                padding: const EdgeInsets.only(
                                                    left: 16),
                                                itemBuilder: (context, index) {
                                                  ProductModel productModel =
                                                      controller
                                                          .productList[index];
                                                  return Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            right: 12),
                                                    child: Row(
                                                      children: [
                                                        SizedBox(
                                                          height: 181,
                                                          width: 115,
                                                          child: Column(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Stack(
                                                                alignment:
                                                                    AlignmentDirectional
                                                                        .bottomEnd,
                                                                children: [
                                                                  NetworkImageWidget(
                                                                    imageUrl: productModel
                                                                        .productImage
                                                                        .toString(),
                                                                    height: 119,
                                                                    width: 115,
                                                                    fit: BoxFit
                                                                        .cover,
                                                                    borderRadius:
                                                                        8,
                                                                  ),
                                                                  GestureDetector(
                                                                    onTap:
                                                                        () async {
                                                                      final double
                                                                          price =
                                                                          double.tryParse(productModel.price.toString()) ??
                                                                              0.0;
                                                                      CartModel
                                                                          cartModel =
                                                                          CartModel(
                                                                        productId:
                                                                            productModel.id,
                                                                        productName:
                                                                            productModel.productName,
                                                                        customerId:
                                                                            FireStoreUtils.getCurrentUid(),
                                                                        vendorId:
                                                                            productModel.vendorId,
                                                                        itemPrice:
                                                                            price,
                                                                        totalAmount:
                                                                            price *
                                                                                1,
                                                                        quantity:
                                                                            1,
                                                                        taxes: Constant.taxMode ==
                                                                                'product_wise'
                                                                            ? productModel.taxes
                                                                            : null,
                                                                      );
                                                                      String addOnsJson = cartModel.addOns !=
                                                                              null
                                                                          ? jsonEncode(
                                                                              cartModel.addOns)
                                                                          : '[]';

                                                                      String variationJson = cartModel.variation !=
                                                                              null
                                                                          ? jsonEncode(
                                                                              cartModel.variation)
                                                                          : 'null';
                                                                      bool isItemInCart = await controller
                                                                          .cartDatabaseHelper
                                                                          .isItemInCart(
                                                                        cartModel
                                                                            .productId
                                                                            .toString(),
                                                                        variationJson,
                                                                        addOnsJson,
                                                                      );
                                                                      if (isItemInCart) {
                                                                        ShowToastDialog.showToast(
                                                                            "This item is already in your cart.".tr);
                                                                        return;
                                                                      } else {
                                                                        try {
                                                                          await controller
                                                                              .cartDatabaseHelper
                                                                              .insertCartItem(cartModel);
                                                                          controller
                                                                              .getCartItems();
                                                                          ShowToastDialog.showToast(
                                                                              "Item added to cart.".tr);
                                                                        } catch (e) {
                                                                          ShowToastDialog.showToast(
                                                                              "Failed to add item to cart".tr);
                                                                        }
                                                                      }
                                                                    },
                                                                    child:
                                                                        Container(
                                                                      margin: const EdgeInsets
                                                                          .fromLTRB(
                                                                          0,
                                                                          0,
                                                                          8,
                                                                          8),
                                                                      height:
                                                                          28,
                                                                      width: 28,
                                                                      decoration: BoxDecoration(
                                                                          shape: BoxShape
                                                                              .circle,
                                                                          color: themeChange.isDarkTheme()
                                                                              ? AppThemeData.grey1000
                                                                              : AppThemeData.grey50),
                                                                      child:
                                                                          Center(
                                                                        child: SvgPicture.asset(
                                                                            "assets/icons/ic_add.svg"),
                                                                      ),
                                                                    ),
                                                                  )
                                                                ],
                                                              ),
                                                              spaceH(height: 8),
                                                              Column(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  Row(
                                                                    children: [
                                                                      SvgPicture
                                                                          .asset(
                                                                        "assets/icons/ic_food_type.svg",
                                                                        color: productModel.foodType ==
                                                                                "Veg"
                                                                            ? themeChange.isDarkTheme()
                                                                                ? AppThemeData.success200
                                                                                : AppThemeData.success400
                                                                            : themeChange.isDarkTheme()
                                                                                ? AppThemeData.danger200
                                                                                : AppThemeData.danger400,
                                                                        height:
                                                                            14,
                                                                        width:
                                                                            14,
                                                                      ),
                                                                      spaceW(
                                                                          width:
                                                                              4),
                                                                      Expanded(
                                                                        child:
                                                                            TextCustom(
                                                                          title: productModel
                                                                              .productName
                                                                              .toString(),
                                                                          fontSize:
                                                                              14,
                                                                          fontFamily:
                                                                              FontFamily.light,
                                                                          textAlign:
                                                                              TextAlign.start,
                                                                          color: themeChange.isDarkTheme()
                                                                              ? AppThemeData.grey50
                                                                              : AppThemeData.grey1000,
                                                                        ),
                                                                      )
                                                                    ],
                                                                  ),
                                                                  TextCustom(
                                                                    title: Constant.amountShow(
                                                                        amount: productModel
                                                                            .price
                                                                            .toString()),
                                                                    fontSize:
                                                                        14,
                                                                    fontFamily:
                                                                        FontFamily
                                                                            .regular,
                                                                    color: themeChange.isDarkTheme()
                                                                        ? AppThemeData
                                                                            .grey50
                                                                        : AppThemeData
                                                                            .grey1000,
                                                                  )
                                                                ],
                                                              )
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                }),
                                          ),
                                        ],
                                      ),
                                      spaceH(height: 24),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "Offers".tr,
                                              fontSize: 14,
                                              fontFamily: FontFamily.medium,
                                              color: themeChange.isDarkTheme()
                                                  ? AppThemeData.grey50
                                                  : AppThemeData.grey1000,
                                            ),
                                            spaceH(height: 8),
                                            GestureDetector(
                                              onTap: () async {
                                                final value = await Get.to(
                                                    const CouponScreenView());
                                                if (value != null) {
                                                  CouponModel coupon = value;
                                                  if (double.parse(controller
                                                          .calculateItemTotal()
                                                          .toString()) <
                                                      double.parse(coupon
                                                          .minAmount
                                                          .toString())) {
                                                    ShowToastDialog.showToast(
                                                        "minimum_amount"
                                                            .trParams({
                                                      'amount':
                                                          Constant.amountShow(
                                                              amount: coupon
                                                                  .minAmount)
                                                    }));
                                                    return;
                                                  }
                                                  controller.selectedCoupon
                                                      .value = coupon;
                                                  controller.couponCode.value =
                                                      controller.selectedCoupon
                                                          .value.code
                                                          .toString();
                                                  if (coupon.isFix == true) {
                                                    controller.couponAmount
                                                            .value =
                                                        double.parse(coupon
                                                            .amount
                                                            .toString());
                                                  } else {
                                                    controller.couponAmount
                                                        .value = double.parse(
                                                            controller
                                                                .calculateItemTotal()
                                                                .toString()) *
                                                        double.parse(coupon
                                                            .amount
                                                            .toString()) /
                                                        100;
                                                  }
                                                }
                                              },
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.all(16),
                                                decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                    color: themeChange
                                                            .isDarkTheme()
                                                        ? AppThemeData
                                                            .secondary600
                                                        : AppThemeData
                                                            .secondary50),
                                                child: Row(
                                                  children: [
                                                    Image.asset(
                                                      "assets/animation/offer.gif",
                                                      height: 34,
                                                    ),
                                                    spaceW(width: 4),
                                                    Expanded(
                                                      child:
                                                          controller.couponCode
                                                                  .value.isEmpty
                                                              ? Row(
                                                                  children: [
                                                                    Expanded(
                                                                      child:
                                                                          TextCustom(
                                                                        title: "Apply coupon code for discount"
                                                                            .tr,
                                                                        fontSize:
                                                                            12,
                                                                        fontFamily:
                                                                            FontFamily.light,
                                                                        maxLine:
                                                                            2,
                                                                        textAlign:
                                                                            TextAlign.start,
                                                                        color: themeChange.isDarkTheme()
                                                                            ? AppThemeData.grey50
                                                                            : AppThemeData.grey1000,
                                                                      ),
                                                                    ),
                                                                    spaceW(
                                                                        width:
                                                                            8),
                                                                    SvgPicture
                                                                        .asset(
                                                                      "assets/icons/ic_arrow_right.svg",
                                                                      color: themeChange.isDarkTheme()
                                                                          ? AppThemeData
                                                                              .grey400
                                                                          : AppThemeData
                                                                              .grey600,
                                                                    )
                                                                  ],
                                                                )
                                                              : Row(
                                                                  children: [
                                                                    Expanded(
                                                                      child:
                                                                          Column(
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.start,
                                                                        children: [
                                                                          TextCustom(
                                                                            title:
                                                                                controller.selectedCoupon.value.code.toString(),
                                                                            fontSize:
                                                                                16,
                                                                            fontFamily:
                                                                                FontFamily.medium,
                                                                            maxLine:
                                                                                2,
                                                                            textAlign:
                                                                                TextAlign.start,
                                                                            color: themeChange.isDarkTheme()
                                                                                ? AppThemeData.grey50
                                                                                : AppThemeData.grey1000,
                                                                          ),
                                                                          TextCustom(
                                                                            title:
                                                                                controller.selectedCoupon.value.title.toString(),
                                                                            fontSize:
                                                                                12,
                                                                            fontFamily:
                                                                                FontFamily.light,
                                                                            maxLine:
                                                                                2,
                                                                            textAlign:
                                                                                TextAlign.start,
                                                                            color: themeChange.isDarkTheme()
                                                                                ? AppThemeData.grey50
                                                                                : AppThemeData.grey1000,
                                                                          )
                                                                        ],
                                                                      ),
                                                                    ),
                                                                    spaceW(
                                                                        width:
                                                                            8),
                                                                    GestureDetector(
                                                                      onTap:
                                                                          () {
                                                                        controller
                                                                            .couponCode
                                                                            .value = "";
                                                                        controller
                                                                            .couponAmount
                                                                            .value = 0.0;
                                                                        controller
                                                                            .update();
                                                                      },
                                                                      child:
                                                                          TextCustom(
                                                                        title: "Remove"
                                                                            .tr,
                                                                        fontSize:
                                                                            16,
                                                                        fontFamily:
                                                                            FontFamily.bold,
                                                                        color: themeChange.isDarkTheme()
                                                                            ? AppThemeData.grey50
                                                                            : AppThemeData.grey1000,
                                                                      ),
                                                                    )
                                                                  ],
                                                                ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      spaceH(height: 24),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "Type".tr,
                                              fontSize: 14,
                                              fontFamily: FontFamily.medium,
                                              color: themeChange.isDarkTheme()
                                                  ? AppThemeData.grey50
                                                  : AppThemeData.grey1000,
                                            ),
                                            spaceH(height: 8),
                                            ContainerCustom(
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: 0, vertical: 8),
                                              child: Obx(
                                                () => Row(
                                                  children: [
                                                    Expanded(
                                                      child: Row(
                                                        children: [
                                                          Radio<String>(
                                                            activeColor:
                                                                AppThemeData
                                                                    .orange300,
                                                            value:
                                                                'home_delivery',
                                                            groupValue: controller
                                                                .selectedDeliveryType
                                                                .value,
                                                            onChanged: (value) {
                                                              controller
                                                                  .selectedDeliveryType
                                                                  .value = value!;
                                                              controller
                                                                  .calculationOfDeliveryCharge();
                                                            },
                                                          ),
                                                          TextCustom(
                                                            title:
                                                                "Home Delivery"
                                                                    .tr,
                                                            color: themeChange
                                                                    .isDarkTheme()
                                                                ? AppThemeData
                                                                    .grey100
                                                                : AppThemeData
                                                                    .grey900,
                                                            fontFamily: controller
                                                                        .selectedDeliveryType
                                                                        .value ==
                                                                    'home_delivery'
                                                                ? FontFamily
                                                                    .bold
                                                                : FontFamily
                                                                    .medium,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: Row(
                                                        children: [
                                                          Radio<String>(
                                                            activeColor:
                                                                AppThemeData
                                                                    .orange300,
                                                            value: 'take_away',
                                                            groupValue: controller
                                                                .selectedDeliveryType
                                                                .value,
                                                            onChanged: (value) {
                                                              controller
                                                                  .selectedDeliveryType
                                                                  .value = value!;
                                                              controller
                                                                  .calculationOfDeliveryCharge();
                                                            },
                                                          ),
                                                          TextCustom(
                                                            title:
                                                                "Take Away".tr,
                                                            color: themeChange
                                                                    .isDarkTheme()
                                                                ? AppThemeData
                                                                    .grey100
                                                                : AppThemeData
                                                                    .grey900,
                                                            fontFamily: controller
                                                                        .selectedDeliveryType
                                                                        .value ==
                                                                    'take_away'
                                                                ? FontFamily
                                                                    .bold
                                                                : FontFamily
                                                                    .medium,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                      spaceH(height: 24),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "Delivery Address".tr,
                                              fontSize: 16,
                                              fontFamily: FontFamily.medium,
                                              color: themeChange.isDarkTheme()
                                                  ? AppThemeData.grey50
                                                  : AppThemeData.grey1000,
                                            ),
                                            spaceH(height: 8),
                                            ContainerCustom(
                                              child: Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  SvgPicture.asset(
                                                    Constant
                                                                .currentLocation
                                                                .value!
                                                                .addressAs ==
                                                            "Home"
                                                        ? "assets/icons/ic_home2.svg"
                                                        : Constant
                                                                    .currentLocation
                                                                    .value!
                                                                    .addressAs ==
                                                                "Work"
                                                            ? "assets/icons/ic_work.svg"
                                                            : Constant
                                                                        .currentLocation
                                                                        .value!
                                                                        .addressAs ==
                                                                    "Friends and Family"
                                                                ? "assets/icons/ic_user.svg"
                                                                : "assets/icons/ic_location.svg",
                                                    color: AppThemeData
                                                        .accessibleBrandAccent(
                                                            isDarkTheme: themeChange
                                                                .isDarkTheme()),
                                                  ),
                                                  spaceW(width: 8),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        TextCustom(
                                                          title: Constant
                                                              .currentLocation
                                                              .value!
                                                              .addressAs
                                                              .toString(),
                                                          fontSize: 14,
                                                          fontFamily:
                                                              FontFamily.light,
                                                          textAlign:
                                                              TextAlign.start,
                                                          color: themeChange
                                                                  .isDarkTheme()
                                                              ? AppThemeData
                                                                  .grey200
                                                              : AppThemeData
                                                                  .grey800,
                                                        ),
                                                        spaceH(height: 2),
                                                        TextCustom(
                                                          title: Constant
                                                              .currentLocation
                                                              .value!
                                                              .address
                                                              .toString(),
                                                          fontSize: 16,
                                                          fontFamily:
                                                              FontFamily.medium,
                                                          maxLine: 1,
                                                          textAlign:
                                                              TextAlign.start,
                                                          textOverflow:
                                                              TextOverflow
                                                                  .ellipsis,
                                                          color: themeChange
                                                                  .isDarkTheme()
                                                              ? AppThemeData
                                                                  .grey100
                                                              : AppThemeData
                                                                  .grey900,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  spaceW(width: 8),
                                                  GestureDetector(
                                                      onTap: () async {
                                                        final value = await Get.to(
                                                            SelectAddressView());
                                                        if (value == true) {
                                                          controller
                                                              .calculationOfDeliveryCharge();
                                                        }
                                                      },
                                                      child: SvgPicture.asset(
                                                          "assets/icons/ic_edit_2.svg")),
                                                ],
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                      spaceH(height: 24),

                                      // Payment method
                                      if (controller.selectedPaymentMethod.value
                                          .isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 16),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              TextCustom(
                                                title: "Payment Method".tr,
                                                fontSize: 16,
                                                fontFamily: FontFamily.medium,
                                                color: themeChange.isDarkTheme()
                                                    ? AppThemeData.grey50
                                                    : AppThemeData.grey1000,
                                              ),
                                              spaceH(height: 8),
                                              ContainerCustom(
                                                child: Row(
                                                  children: [
                                                    Container(
                                                        height: 46,
                                                        width: 46,
                                                        padding:
                                                            const EdgeInsets
                                                                .all(10),
                                                        decoration:
                                                            BoxDecoration(
                                                          shape:
                                                              BoxShape.circle,
                                                          color: themeChange
                                                                  .isDarkTheme()
                                                              ? AppThemeData
                                                                  .grey1000
                                                              : AppThemeData
                                                                  .grey50,
                                                        ),
                                                        child: controller
                                                                    .selectedPaymentMethod
                                                                    .value ==
                                                                PaymentMethodCode
                                                                    .wallet
                                                            ? SvgPicture.asset(
                                                                "assets/icons/ic_wallet2.svg",
                                                                color: AppThemeData
                                                                    .orange300,
                                                              )
                                                            : SvgPicture.asset(
                                                                "assets/icons/ic_cash.svg",
                                                              )),
                                                    const SizedBox(width: 12),
                                                    TextCustom(
                                                      title: controller
                                                                  .selectedPaymentMethod
                                                                  .value ==
                                                              PaymentMethodCode
                                                                  .wallet
                                                          ? "Koolbox Wallet".tr
                                                          : "Cash on Delivery"
                                                              .tr,
                                                      fontSize: 16,
                                                      fontFamily:
                                                          FontFamily.medium,
                                                      color: themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData.grey100
                                                          : AppThemeData
                                                              .grey900,
                                                    ),
                                                    const Spacer(),
                                                    GestureDetector(
                                                        onTap: () {
                                                          showModalBottomSheet(
                                                              context: context,
                                                              isScrollControlled:
                                                                  true,
                                                              backgroundColor: themeChange
                                                                      .isDarkTheme()
                                                                  ? AppThemeData
                                                                      .grey1000
                                                                  : AppThemeData
                                                                      .grey50,
                                                              builder:
                                                                  (context) {
                                                                return const PaymentMethodView();
                                                              });
                                                        },
                                                        child: SvgPicture.asset(
                                                            "assets/icons/ic_edit_2.svg"))
                                                  ],
                                                ),
                                              ),
                                              spaceH(height: 24),
                                            ],
                                          ),
                                        ),

                                      // Bill Details
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "Bill Details".tr,
                                              fontSize: 16,
                                              fontFamily: FontFamily.medium,
                                              color: themeChange.isDarkTheme()
                                                  ? AppThemeData.grey50
                                                  : AppThemeData.grey1000,
                                            ),
                                            spaceH(height: 8),
                                            ContainerCustom(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  PriceRowView(
                                                      title: "Item Total".tr,
                                                      price: Constant.amountShow(
                                                          amount: controller
                                                              .calculateItemTotal()
                                                              .toString()),
                                                      priceColor: themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData.grey100
                                                          : AppThemeData
                                                              .grey900,
                                                      titleColor: themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData
                                                              .darkSecondaryText
                                                          : AppThemeData
                                                              .lightSecondaryText),
                                                  spaceH(height: 12),
                                                  PriceRowView(
                                                      title: "Discount".tr,
                                                      price:
                                                          "-${Constant.amountShow(amount: controller.couponAmount.toString())}",
                                                      priceColor: themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData
                                                              .success200
                                                          : AppThemeData
                                                              .success400,
                                                      titleColor: themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData
                                                              .darkSecondaryText
                                                          : AppThemeData
                                                              .lightSecondaryText),
                                                  spaceH(height: 12),
                                                  PriceRowView(
                                                      title: "Delivery Fee".tr,
                                                      price: (controller
                                                                  .selectedDeliveryType
                                                                  .value ==
                                                              'take_away')
                                                          ? "Free"
                                                          : (Constant.isDeliveryCharge ==
                                                                      true &&
                                                                  controller
                                                                          .restaurantModel
                                                                          .value
                                                                          .isSelfDelivery !=
                                                                      true)
                                                              ? Constant.amountShow(
                                                                  amount: controller
                                                                      .deliveryFee
                                                                      .value
                                                                      .toString())
                                                              : "Free".tr,
                                                      priceColor: AppThemeData
                                                          .secondary300,
                                                      titleColor: themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData
                                                              .darkSecondaryText
                                                          : AppThemeData
                                                              .lightSecondaryText),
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
                                                          .selectedDeliveryType
                                                          .value !=
                                                      'take_away')
                                                    Obx(() {
                                                      return GestureDetector(
                                                        onTap: () {
                                                          showDialog(
                                                            context: context,
                                                            builder: (_) =>
                                                                TipDialog(
                                                                    controller:
                                                                        controller),
                                                          );
                                                        },
                                                        child: PriceRowView(
                                                          title:
                                                              "Delivery Tip".tr,
                                                          price: controller
                                                                  .selectedTip
                                                                  .value
                                                                  .isEmpty
                                                              ? "Add Tip".tr
                                                              : Constant.amountShow(
                                                                  amount: controller
                                                                      .selectedTip
                                                                      .value),
                                                          priceColor:
                                                              AppThemeData
                                                                  .orange300,
                                                          titleColor: themeChange
                                                                  .isDarkTheme()
                                                              ? AppThemeData
                                                                  .darkSecondaryText
                                                              : AppThemeData
                                                                  .lightSecondaryText,
                                                        ),
                                                      );
                                                    }).paddingOnly(bottom: 12),
                                                  GestureDetector(
                                                    onTap: () {
                                                      showDialog(
                                                        context: context,
                                                        builder: (_) =>
                                                            GSTDetailsPopup(
                                                          controller:
                                                              controller,
                                                          itemTotal: controller
                                                              .calculateItemTotal(),
                                                          coupon: controller
                                                              .couponAmount
                                                              .value,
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
                                                          controller
                                                              .packagingFee
                                                              .value +
                                                          controller.platformFee
                                                              .value;

                                                      return PriceRowView(
                                                        title: "",
                                                        price:
                                                            Constant.amountShow(
                                                          amount: totalTax
                                                              .toString(),
                                                        ),
                                                        priceColor: themeChange
                                                                .isDarkTheme()
                                                            ? AppThemeData
                                                                .grey100
                                                            : AppThemeData
                                                                .grey900,
                                                        titleColor: themeChange
                                                                .isDarkTheme()
                                                            ? AppThemeData
                                                                .darkSecondaryText
                                                            : AppThemeData
                                                                .lightSecondaryText,
                                                        titleWidget: Row(
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          children: [
                                                            TextCustom(
                                                              title:
                                                                  "Tax & Other"
                                                                      .tr,
                                                              fontSize: 14,
                                                              color: themeChange.isDarkTheme()
                                                                  ? AppThemeData
                                                                      .darkSecondaryText
                                                                  : AppThemeData
                                                                      .lightSecondaryText,
                                                              isUnderLine: true,
                                                            ),
                                                            SizedBox(width: 4),
                                                            Icon(
                                                              Icons
                                                                  .error_outline,
                                                              size: 16,
                                                              color: themeChange.isDarkTheme()
                                                                  ? AppThemeData
                                                                      .darkSecondaryText
                                                                  : AppThemeData
                                                                      .lightSecondaryText,
                                                            ),
                                                          ],
                                                        ),
                                                      );
                                                    }),
                                                  ),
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
                                                  Row(
                                                    children: [
                                                      TextCustom(
                                                          title: "Total".tr,
                                                          fontSize: 16,
                                                          textAlign:
                                                              TextAlign.start,
                                                          fontFamily: FontFamily
                                                              .regular,
                                                          color: AppThemeData
                                                              .orange300),
                                                      const Spacer(),
                                                      TextCustom(
                                                        title: Constant.amountShow(
                                                            amount: controller
                                                                .calculateFinalAmount()
                                                                .toString()),
                                                        fontSize: 16,
                                                        fontFamily:
                                                            FontFamily.bold,
                                                        color: AppThemeData
                                                            .orange300,
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                            spaceH(height: 4),
                                            // if (controller.selectedDeliveryType.value != 'take_away')
                                            TextFieldWidget(
                                                title:
                                                    "Add Delivery Instruction"
                                                        .tr,
                                                hintText: "",
                                                controller: controller
                                                    .deliveryInstruction.value,
                                                onPress: () {})
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                      ],
                    ),
                  ),
                ),
              ),
              bottomNavigationBar: Visibility(
                visible: controller.cartItems.isNotEmpty,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextCustom(
                            title: "Total Amount".tr,
                            fontSize: 14,
                            color: themeChange.isDarkTheme()
                                ? AppThemeData.grey400
                                : AppThemeData.grey600,
                            fontFamily: FontFamily.light,
                          ),
                          TextCustom(
                            title: Constant.amountShow(
                                amount: controller
                                    .calculateFinalAmount()
                                    .toString()),
                            fontSize: 18,
                            color: themeChange.isDarkTheme()
                                ? AppThemeData.grey50
                                : AppThemeData.grey1000,
                            fontFamily: FontFamily.bold,
                          )
                        ],
                      ),
                      (controller.selectedPaymentMethod.value.isNotEmpty)
                          ? RoundShapeButton(
                              title: "Place Order".tr,
                              buttonColor: AppThemeData.orange300,
                              buttonTextColor: AppThemeData.primaryWhite,
                              onTap: () async {
                                final isBothSelfDelivery =
                                    (Constant.isSelfDelivery ?? false) &&
                                        (controller.restaurantModel.value
                                                .isSelfDelivery ??
                                            false);

                                if (controller.selectedDeliveryType.value !=
                                    "take_away") {
                                  if (!isBothSelfDelivery) {
                                    bool isDriverAvailable = await controller
                                        .checkNearestDriverAvailable(
                                      Constant.currentLocation.value!.location
                                              ?.latitude ??
                                          0.0,
                                      Constant.currentLocation.value!.location
                                              ?.longitude ??
                                          0.0,
                                    );

                                    if (!isDriverAvailable) {
                                      showDialog(
                                        context: context,
                                        builder: (context) =>
                                            noDriversAvailable(themeChange),
                                      );
                                      return;
                                    }
                                  }
                                }
                                if (controller.selectedPaymentMethod.value ==
                                    PaymentMethodCode.cashOnDelivery) {
                                  await controller.placeCashOnDeliveryOrder();
                                } else if (controller
                                        .selectedPaymentMethod.value ==
                                    PaymentMethodCode.wallet) {
                                  await controller.walletPayment();
                                }
                              },
                              size: Size(190, ScreenSize.height(6, context)))
                          : RoundShapeButton(
                              title: "Proceed to Pay".tr,
                              buttonColor: AppThemeData.orange300,
                              buttonTextColor: AppThemeData.primaryWhite,
                              onTap: () async {
                                bool isValid =
                                    await controller.validateBeforeCheckout();

                                if (!isValid) return;

                                showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: themeChange.isDarkTheme()
                                        ? AppThemeData.grey1000
                                        : AppThemeData.grey50,
                                    builder: (context) {
                                      return const PaymentMethodView();
                                    });
                              },
                              size: Size(190, ScreenSize.height(6, context)))
                    ],
                  ),
                ),
              ),
            ),
          );
        });
  }

  Dialog noDriversAvailable(dynamic themeChange) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppThemeData.radiusLarge),
      ),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: Container(
        padding:
            const EdgeInsets.only(left: 20, top: 20, right: 20, bottom: 20),
        decoration: BoxDecoration(
          shape: BoxShape.rectangle,
          color: themeChange.isDarkTheme()
              ? AppThemeData.darkElevatedSurface
              : AppThemeData.lightSurface,
          borderRadius: BorderRadius.circular(AppThemeData.radiusDialog),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.delivery_dining,
              size: 50,
              color: AppThemeData.primary300,
            ),
            SizedBox(height: 6),
            TextCustom(
              title: "No Nearest Driver Available".tr,
              fontSize: 20,
              fontFamily: FontFamily.bold,
              maxLine: 2,
              color: themeChange.isDarkTheme()
                  ? AppThemeData.grey50
                  : AppThemeData.grey1000,
            ),
            const SizedBox(
              height: 5,
            ),
            TextCustom(
              title:
                  "Currently, no delivery drivers are available within your delivery radius. Please try again in a few minutes."
                      .tr,
              fontSize: 14,
              color: themeChange.isDarkTheme()
                  ? AppThemeData.grey50
                  : AppThemeData.grey1000,
              textAlign: TextAlign.center,
              maxLine: 5,
            ),
          ],
        ),
      ),
    );
  }
}

class GSTDetailsPopup extends StatelessWidget {
  final MyCartController controller;
  final double itemTotal;
  final double coupon;
  final dynamic themeChange;

  const GSTDetailsPopup({
    super.key,
    required this.controller,
    required this.itemTotal,
    required this.coupon,
    required this.themeChange,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppThemeData.radiusLarge),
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
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (Constant.isDeliveryCharge == true &&
                      controller.deliveryTaxAmount.value > 0 &&
                      controller.restaurantModel.value.isSelfDelivery != true)
                    ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: controller.deliveryTaxList.length,
                      itemBuilder: (context, index) {
                        TaxModel tax = controller.deliveryTaxList[index];
                        double amount = Constant.calculateTax(
                          amount: controller.deliveryFee.toString(),
                          taxModel: tax,
                        );
                        return PriceRowView(
                          title:
                              "${tax.name} (${tax.isFix == true ? Constant.amountShow(amount: tax.value) : "${tax.value}%"})",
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
                  if (Constant.isDeliveryCharge == true &&
                      controller.deliveryTaxAmount.value > 0 &&
                      controller.restaurantModel.value.isSelfDelivery != true)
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
                  ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: controller.restaurantTaxList.length,
                    itemBuilder: (context, index) {
                      TaxModel tax = controller.restaurantTaxList[index];
                      double amount = Constant.calculateTax(
                        amount: (itemTotal - coupon).toString(),
                        taxModel: tax,
                      );
                      return PriceRowView(
                        title:
                            "${tax.name} (${tax.isFix == true ? Constant.amountShow(amount: tax.value) : "${tax.value}%"})",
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
                  if (Constant.platFormFeeSetting != null &&
                      Constant.platFormFeeSetting!.platformFeeActive == true &&
                      Constant.platFormFeeSetting!.platformFee != null &&
                      Constant.platFormFeeSetting!.platformFee != "0")
                    PriceRowView(
                      title: "Platform Fee".tr,
                      price: Constant.amountShow(
                          amount: Constant.platFormFeeSetting!.platformFee
                              .toString()),
                      priceColor: AppThemeData.accessibleBrandAccent(
                          isDarkTheme: themeChange.isDarkTheme()),
                      titleColor: themeChange.isDarkTheme()
                          ? AppThemeData.grey400
                          : AppThemeData.grey600,
                    ).paddingOnly(top: 10),
                  if (Constant.platFormFeeSetting!.packagingFeeActive == true &&
                      controller.restaurantModel.value.packagingFee != null &&
                      controller.restaurantModel.value.packagingFee!.active ==
                          true &&
                      controller.restaurantModel.value.packagingFee!.price !=
                          null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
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
                        PriceRowView(
                          title: "Restaurant Packaging Fee".tr,
                          price: Constant.amountShow(
                            amount: controller
                                .restaurantModel.value.packagingFee!.price
                                .toString(),
                          ),
                          priceColor: AppThemeData.accessibleBrandAccent(
                              isDarkTheme: themeChange.isDarkTheme()),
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
                    ),
                  if (Constant.platFormFeeSetting!.packagingFeeActive == true &&
                      controller.restaurantModel.value.packagingFee != null &&
                      controller.restaurantModel.value.packagingFee!.active ==
                          true &&
                      controller.restaurantModel.value.packagingFee!.price !=
                          null)
                    ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: controller.packagingTaxList.length,
                      itemBuilder: (context, index) {
                        TaxModel tax = controller.packagingTaxList[index];
                        double amount = Constant.calculateTax(
                          amount: controller.packagingFee.toString(),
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

class TipDialog extends StatelessWidget {
  final MyCartController controller;

  const TipDialog({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    RxString tempTip = controller.selectedTip.value.obs;
    return Dialog(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppThemeData.radiusDialog)),
      backgroundColor: themeChange.isDarkTheme()
          ? AppThemeData.darkElevatedSurface
          : AppThemeData.lightSurface,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextCustom(
              title:
                  "Support your delivery partner! Even a small tip can brighten their day.🚴‍♂️",
              fontSize: 14,
              maxLine: 3,
              color: themeChange.isDarkTheme()
                  ? AppThemeData.lightSurface
                  : AppThemeData.lightText,
            ),
            const SizedBox(height: 20),
            Obx(() {
              return Wrap(
                crossAxisAlignment: WrapCrossAlignment.start,
                alignment: WrapAlignment.start,
                children: List.generate(
                  controller.tipAmountList.length,
                  (index) {
                    String item = controller.tipAmountList[index];
                    return GestureDetector(
                      onTap: () {
                        tempTip.value = item;
                        if (item != "other") {
                          controller.deliveryTipAmountController.value.clear();
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8, right: 8),
                        child: Container(
                          decoration: BoxDecoration(
                            color: tempTip.value == item
                                ? AppThemeData.secondary300
                                : themeChange.isDarkTheme()
                                    ? AppThemeData.grey800
                                    : AppThemeData.grey200,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          child: TextCustom(
                            fontSize: 14,
                            title: item == "other"
                                ? "Other".tr
                                : "+ ${Constant.amountShow(amount: item)}",
                            color: tempTip.value == item
                                ? AppThemeData.lightText
                                : themeChange.isDarkTheme()
                                    ? AppThemeData.grey400
                                    : AppThemeData.grey600,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
            Obx(() {
              if (tempTip.value == "other") {
                return Column(
                  children: [
                    const SizedBox(height: 12),
                    TextFieldWidget(
                      onPress: () {},
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      title: "Add Delivery Tip Amount".tr,
                      controller: controller.deliveryTipAmountController.value,
                      hintText: 'Enter Amount'.tr,
                    ),
                    const SizedBox(height: 15),
                  ],
                );
              }
              return const SizedBox();
            }),
            spaceH(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: RoundShapeButton(
                  title: "Done".tr,
                  buttonColor: AppThemeData.orange300,
                  buttonTextColor: AppThemeData.primaryWhite,
                  onTap: () {
                    if (tempTip.value == "other") {
                      if (controller
                          .deliveryTipAmountController.value.text.isEmpty) {
                        return;
                      }
                      tempTip.value =
                          controller.deliveryTipAmountController.value.text;
                    }
                    controller.selectedTip.value = tempTip.value;
                    Navigator.pop(context);
                  },
                  size: Size(120, 42)),
            )
          ],
        ),
      ),
    );
  }
}

import 'package:customer/app/models/addons_model.dart';
import 'package:customer/app/models/cart_model.dart';
import 'package:customer/app/models/product_model.dart';
import 'package:customer/app/models/variation_model.dart';
import 'package:customer/app/widget/global_widgets.dart';
import 'package:customer/app/widget/network_image_widget.dart';
import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant_widgets/round_shape_button.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

String getVariationText(VariationModel? variation) {
  if (variation == null) return '';

  final optionNames =
      variation.optionList?.map((e) => e.name).whereType<String>().toList() ??
          [];

  if (optionNames.isEmpty) return variation.name ?? '';

  return '${variation.name} • ${optionNames.join(", ")}';
}

double getItemTotalPrice(CartModel item) {
  final price = item.itemPrice ?? 0.0;
  final qty = item.quantity ?? 1;
  return price * qty;
}

class ExistingCartItemsBottomSheet extends StatelessWidget {
  final RxList<CartModel> cartItemsList;
  final String productId;
  final Function(CartModel cartModel, int newQty) onUpdateQty;
  final Function(CartModel cartModel) onRemove;
  final VoidCallback onAddCustomization;

  const ExistingCartItemsBottomSheet({
    super.key,
    required this.cartItemsList,
    required this.productId,
    required this.onUpdateQty,
    required this.onRemove,
    required this.onAddCustomization,
  });

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextCustom(
              title: "Your Customizations",
              fontSize: 18,
              fontFamily: FontFamily.bold,
              color: AppThemeData.grey500,
            ),
            spaceH(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FutureBuilder(
                      future: FireStoreUtils.getProductByID(productId),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return Container();
                        }
                        ProductModel product = snapshot.data ?? ProductModel();
                        return Row(
                          children: [
                            NetworkImageWidget(
                              imageUrl: product.productImage.toString(),
                              height: 50,
                              width: 50,
                              borderRadius: 12,
                            ),
                            SizedBox(width: 12),
                            TextCustom(
                              title: product.productName ?? "",
                              fontSize: 18,
                              fontFamily: FontFamily.bold,
                              color: themeChange.isDarkTheme()
                                  ? AppThemeData.grey50
                                  : AppThemeData.grey1000,
                            ),
                          ],
                        );
                      },
                    ),
                    spaceH(height: 16),
                    Obx(() {
                      final items = cartItemsList
                          .where((e) => e.productId == productId)
                          .toList();
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          CartModel item = items[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: themeChange.isDarkTheme()
                                  ? AppThemeData.grey800
                                  : AppThemeData.grey100,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      TextCustom(
                                        title: getVariationText(item.variation),
                                        fontSize: 14,
                                      ),
                                      spaceH(height: 2),
                                      if ((item.addOns ?? []).isNotEmpty)
                                        TextCustom(
                                          title: (item.addOns ?? [])
                                              .map((addon) {
                                                if (addon is AddonsModel) {
                                                  return addon.name ?? "";
                                                } else if (addon
                                                    is Map<String, dynamic>) {
                                                  return AddonsModel.fromJson(
                                                              addon)
                                                          .name ??
                                                      "";
                                                }
                                                return "";
                                              })
                                              .where((e) => e.isNotEmpty)
                                              .join(", "),
                                          fontSize: 14,
                                          maxLine: 3,
                                          fontFamily: FontFamily.light,
                                          textAlign: TextAlign.start,
                                          color: themeChange.isDarkTheme()
                                              ? AppThemeData.grey50
                                              : AppThemeData.grey1000,
                                        ),
                                      TextCustom(
                                          title: Constant.amountShow(
                                              amount: getItemTotalPrice(item)
                                                  .toString())),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 6),
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                          color: AppThemeData
                                              .accessibleBrandAccent(
                                                  isDarkTheme: themeChange
                                                      .isDarkTheme()))),
                                  child: Row(
                                    children: [
                                      InkWell(
                                        onTap: () {
                                          if ((item.quantity ?? 1) > 1) {
                                            onUpdateQty(
                                                item, item.quantity! - 1);
                                          } else {
                                            onRemove(item);
                                          }
                                        },
                                        child: SvgPicture.asset(
                                          "assets/icons/ic_minus.svg",
                                          height: 20,
                                          colorFilter: ColorFilter.mode(
                                              AppThemeData
                                                  .accessibleBrandAccent(
                                                      isDarkTheme: themeChange
                                                          .isDarkTheme()),
                                              BlendMode.srcIn),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12),
                                        child: TextCustom(
                                          title: item.quantity.toString(),
                                          fontSize: 16,
                                          fontFamily: FontFamily.medium,
                                          color: AppThemeData
                                              .accessibleBrandAccent(
                                                  isDarkTheme: themeChange
                                                      .isDarkTheme()),
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () {
                                          onUpdateQty(item, item.quantity! + 1);
                                        },
                                        child: SvgPicture.asset(
                                          "assets/icons/ic_add.svg",
                                          colorFilter: ColorFilter.mode(
                                            AppThemeData.accessibleBrandAccent(
                                                isDarkTheme:
                                                    themeChange.isDarkTheme()),
                                            BlendMode.srcIn,
                                          ),
                                          height: 20,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    }),
                    spaceH(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: RoundShapeButton(
                            title: "Add new customization",
                            buttonColor: AppThemeData.orange300,
                            buttonTextColor: AppThemeData.primaryWhite,
                            onTap: onAddCustomization,
                            size: Size(double.infinity, 44),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )
          ],
        ));
  }
}

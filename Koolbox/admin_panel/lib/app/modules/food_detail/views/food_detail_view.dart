// ignore_for_file: deprecated_member_use

import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/models/addons_model.dart';
import 'package:admin_panel/app/models/product_model.dart';
import 'package:admin_panel/app/models/tax_model.dart';
import 'package:admin_panel/app/models/variation_model.dart';
import 'package:admin_panel/app/models/vendor_model.dart';
import 'package:admin_panel/app/modules/food_detail/controllers/food_detail_controller.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/app/utils/screen_size.dart';
import 'package:admin_panel/widget/common_ui.dart';
import 'package:admin_panel/widget/container_custom.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/screen_header_card.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

/// Food detail page — shows every field of a ProductModel in a layered,
/// responsive layout:
///   * Hero card: image + overlay badges + name, vendor, tag, rating,
///     price/discount, description, food type chip, stock pill.
///   * Stats grid: category / sub-category / prep time / max quantity /
///     item tag / created at.
///   * Addons panel (with per-addon stock indicator).
///   * Variations panel (each variation shows its options + inline prices).
class FoodDetailView extends GetView<FoodDetailController> {
  const FoodDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<FoodDetailController>(
      init: FoodDetailController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
          appBar: CommonUI.appBarCustom(themeChange: themeChange, scaffoldKey: controller.scaffoldKeyDrawer, context: context),
          drawer: Drawer(
            width: 270,
            backgroundColor: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
            child: const MenuWidget(isDrawer: true),
          ),
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (ResponsiveWidget.isDesktop(context)) ...{const MenuWidget()},
              Expanded(
                child: controller.isLoading.value
                    ? Constant.loader()
                    : Padding(
                        padding: paddingEdgeInsets(),
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ScreenHeaderCard(
                                icon: Icons.fastfood_rounded,
                                title: controller.title.value.tr,
                              ),
                              spaceH(height: 16),
                              _HeroCard(controller: controller, themeChange: themeChange),
                              spaceH(height: 20),
                              _StatsGrid(product: controller.productModel.value, themeChange: themeChange),
                              if ((controller.productModel.value.taxes ?? []).where((t) => t.active == true).isNotEmpty) ...[
                                spaceH(height: 20),
                                _ProductTaxPanel(
                                  taxes: controller.productModel.value.taxes!.where((t) => t.active == true).toList(),
                                  price: controller.productModel.value.price,
                                  themeChange: themeChange,
                                ),
                              ],
                              if ((controller.productModel.value.addonsList ?? []).isNotEmpty) ...[
                                spaceH(height: 20),
                                _AddonsPanel(addons: controller.productModel.value.addonsList!, themeChange: themeChange),
                              ],
                              if ((controller.productModel.value.variationList ?? []).isNotEmpty) ...[
                                spaceH(height: 20),
                                _VariationsPanel(variations: controller.productModel.value.variationList!, themeChange: themeChange),
                              ],
                              spaceH(height: 24),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────── Hero Card ───────────────────────────

class _HeroCard extends StatelessWidget {
  final FoodDetailController controller;
  final DarkThemeProvider themeChange;

  const _HeroCard({required this.controller, required this.themeChange});

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveWidget.isDesktop(context) || ResponsiveWidget.isTablet(context);
    final product = controller.productModel.value;

    return ContainerCustom(
      padding: const EdgeInsets.all(20),
      child: isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: ResponsiveWidget.isDesktop(context) ? 340 : 260,
                  child: _HeroImage(product: product, height: 320, context: context),
                ),
                const SizedBox(width: 24),
                Expanded(child: _HeroInfo(controller: controller, themeChange: themeChange)),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HeroImage(product: product, height: ScreenSize.height(30, context), context: context),
                spaceH(height: 20),
                _HeroInfo(controller: controller, themeChange: themeChange),
              ],
            ),
    );
  }
}

class _HeroImage extends StatelessWidget {
  final ProductModel product;
  final double height;
  final BuildContext context;

  const _HeroImage({required this.product, required this.height, required this.context});

  @override
  Widget build(BuildContext _) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final discountBadge = _discountBadge(product);

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        children: [
          CachedNetworkImage(
            fit: BoxFit.cover,
            height: height,
            width: double.infinity,
            imageUrl: product.productImage.toString(),
            progressIndicatorBuilder: (c, u, d) => Container(
              height: height,
              color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
              alignment: Alignment.center,
              child: const CircularProgressIndicator(),
            ),
            errorWidget: (c, u, e) => Image.asset(
              Constant.userPlaceHolder,
              fit: BoxFit.cover,
              height: height,
              width: double.infinity,
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black.withOpacity(0.0), Colors.black.withOpacity(0.45)],
              ),
            ),
            height: height,
            width: double.infinity,
          ),
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Row(
              children: [
                if (discountBadge != null) ...[
                  _Badge(
                    label: discountBadge,
                    bg: AppThemeData.primary500,
                    textColor: Colors.white,
                    icon: Icons.local_offer,
                  ),
                  const SizedBox(width: 8),
                ],
                _FoodTypeBadge(foodType: product.foodType ?? ''),
                const Spacer(),
                _Badge(
                  label: (product.inStock ?? true) ? "In stock" : "Out of stock",
                  bg: (product.inStock ?? true) ? AppThemeData.green500 : AppThemeData.lynch600,
                  textColor: Colors.white,
                  icon: (product.inStock ?? true) ? Icons.check_circle : Icons.block,
                ),
              ],
            ),
          ),
          if ((product.itemTag ?? '').isNotEmpty)
            Positioned(
              bottom: 12,
              left: 12,
              child: _Badge(
                label: product.itemTag!,
                bg: AppThemeData.primary500,
                textColor: Colors.white,
                icon: Icons.bookmark,
              ),
            ),
        ],
      ),
    );
  }

  String? _discountBadge(ProductModel p) {
    final discount = double.tryParse(p.discount ?? '');
    if (discount == null || discount <= 0) return null;
    if (p.discountType == 'Percentage') return "${discount.toInt()}% OFF";
    if (p.discountType == 'Fixed') return "₹${discount.toInt()} OFF";
    return null;
  }
}

class _HeroInfo extends StatelessWidget {
  final FoodDetailController controller;
  final DarkThemeProvider themeChange;

  const _HeroInfo({required this.controller, required this.themeChange});

  @override
  Widget build(BuildContext context) {
    final product = controller.productModel.value;
    final price = double.tryParse(product.price ?? '');
    final discount = double.tryParse(product.discount ?? '');
    double? finalPrice;
    if (price != null && discount != null && discount > 0) {
      if (product.discountType == 'Percentage' && discount < 100) {
        finalPrice = price - (price * discount / 100);
      } else if (product.discountType == 'Fixed' && discount < price) {
        finalPrice = price - discount;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextCustom(
          title: product.productName ?? '',
          fontSize: 22,
          fontFamily: FontFamily.bold,
          textAlign: TextAlign.start,
          maxLine: 2,
        ),
        if (product.vendorId != null && product.vendorId!.isNotEmpty) ...[
          spaceH(height: 6),
          FutureBuilder<VendorModel?>(
            future: FireStoreUtils.getRestaurantByRestaurantId(product.vendorId.toString()),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const SizedBox.shrink();
              final vendor = snapshot.data ?? VendorModel();
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.storefront_outlined, size: 16, color: AppThemeData.lynch500),
                  spaceW(width: 6),
                  TextCustom(
                    title: "VendorName".trParams({"vendorName": vendor.vendorName.toString()}),
                    fontSize: 13,
                    color: AppThemeData.lynch500,
                    textAlign: TextAlign.start,
                  ),
                ],
              );
            },
          ),
        ],
        spaceH(height: 14),
        _PriceRow(price: price, finalPrice: finalPrice, rawPrice: product.price),
        if (product.createAt != null) ...[
          spaceH(height: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.schedule, size: 14, color: AppThemeData.lynch500),
              spaceW(width: 6),
              TextCustom(
                title: "Created: ${Constant.timestampToDateTime(product.createAt!)}",
                fontSize: 12,
                color: AppThemeData.lynch500,
                textAlign: TextAlign.start,
              ),
            ],
          ),
        ],
        spaceH(height: 16),
        _RatingPill(product: product, themeChange: themeChange),
        spaceH(height: 16),
        if ((product.description ?? '').isNotEmpty)
          TextCustom(
            title: product.description!,
            fontSize: 14,
            color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch600,
            maxLine: 12,
            textAlign: TextAlign.start,
          ),
      ],
    );
  }
}

class _PriceRow extends StatelessWidget {
  final double? price;
  final double? finalPrice;
  final String? rawPrice;

  const _PriceRow({required this.price, required this.finalPrice, required this.rawPrice});

  @override
  Widget build(BuildContext context) {
    final effective = finalPrice ?? price ?? 0;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        TextCustom(
          title: Constant.amountShow(amount: effective.toStringAsFixed(0)),
          fontSize: 28,
          fontFamily: FontFamily.bold,
          color: AppThemeData.primary500,
          textAlign: TextAlign.start,
        ),
        if (finalPrice != null && price != null) ...[
          spaceW(width: 10),
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Text(
              Constant.amountShow(amount: price!.toStringAsFixed(0)),
              style: TextStyle(
                fontFamily: FontFamily.regular,
                fontSize: 14,
                color: AppThemeData.lynch500,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _RatingPill extends StatelessWidget {
  final ProductModel product;
  final DarkThemeProvider themeChange;

  const _RatingPill({required this.product, required this.themeChange});

  @override
  Widget build(BuildContext context) {
    final sum = double.tryParse(product.reviewSum ?? '0') ?? 0;
    final count = double.tryParse(product.reviewCount ?? '0') ?? 0;
    final avg = count == 0 ? 0.0 : (sum / count / 10) * 5;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RatingBar.builder(
            glow: false,
            initialRating: avg,
            minRating: 0,
            allowHalfRating: true,
            itemCount: 5,
            tapOnlyMode: true,
            ignoreGestures: true,
            itemSize: 16,
            itemPadding: const EdgeInsets.symmetric(horizontal: 1),
            unratedColor: themeChange.isDarkTheme() ? AppThemeData.lynch600 : AppThemeData.lynch300,
            itemBuilder: (_, __) => const Icon(Icons.star, color: Colors.orange),
            onRatingUpdate: (_) {},
          ),
          spaceW(width: 10),
          TextCustom(
            title: avg.toStringAsFixed(1),
            fontFamily: FontFamily.bold,
            fontSize: 14,
            textAlign: TextAlign.start,
          ),
          spaceW(width: 6),
          TextCustom(
            title: "(${count.toInt()})",
            fontSize: 12,
            color: AppThemeData.lynch500,
            textAlign: TextAlign.start,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────── Stats Grid ───────────────────────────

class _StatsGrid extends StatelessWidget {
  final ProductModel product;
  final DarkThemeProvider themeChange;

  const _StatsGrid({required this.product, required this.themeChange});

  @override
  Widget build(BuildContext context) {
    final tiles = <_Stat>[
      _Stat(icon: Icons.category_outlined, label: "Category", value: product.categoryModel?.categoryName ?? '—'),
      _Stat(icon: Icons.subdirectory_arrow_right, label: "Sub Category", value: product.subCategoryModel?.subCategoryName ?? '—'),
      _Stat(icon: Icons.timer_outlined, label: "Prep Time", value: (product.preparationTime ?? '').isEmpty ? '—' : "${product.preparationTime} min"),
      _Stat(icon: Icons.shopping_basket_outlined, label: "Max Quantity", value: (product.maxQuantity ?? '').isEmpty ? '—' : product.maxQuantity!),
      _Stat(icon: Icons.bookmark_outline, label: "Item Tag", value: (product.itemTag ?? '').isEmpty ? '—' : product.itemTag!),
      _Stat(icon: Icons.local_offer_outlined, label: "Discount", value: _discountLabel(product)),
    ];

    return ContainerCustom(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(icon: Icons.info_outline, title: "Item Details", color: AppThemeData.primary500),
          spaceH(height: 16),
          LayoutBuilder(builder: (context, constraints) {
            // Choose how many tiles per row based on available width.
            // Keeps each tile ~240-300px wide regardless of screen size,
            // so content never stretches with huge empty right-side space.
            final maxW = constraints.maxWidth;
            int cols;
            if (maxW >= 1200) {
              cols = 4;
            } else if (maxW >= 820) {
              cols = 3;
            } else if (maxW >= 520) {
              cols = 2;
            } else {
              cols = 1;
            }
            const gap = 12.0;
            final tileW = (maxW - gap * (cols - 1)) / cols;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: tiles
                  .map((t) => SizedBox(
                        width: tileW,
                        child: _StatTile(stat: t, themeChange: themeChange),
                      ))
                  .toList(),
            );
          }),
        ],
      ),
    );
  }

  String _discountLabel(ProductModel p) {
    final discount = double.tryParse(p.discount ?? '');
    if (discount == null || discount <= 0) return 'No discount';
    if (p.discountType == 'Percentage') return "${discount.toInt()}%";
    if (p.discountType == 'Fixed') return "₹${discount.toInt()}";
    return p.discount ?? '—';
  }
}

class _Stat {
  final IconData icon;
  final String label;
  final String value;

  _Stat({required this.icon, required this.label, required this.value});
}

class _StatTile extends StatelessWidget {
  final _Stat stat;
  final DarkThemeProvider themeChange;

  const _StatTile({required this.stat, required this.themeChange});

  @override
  Widget build(BuildContext context) {
    final dark = themeChange.isDarkTheme();
    final muted = dark ? AppThemeData.lynch400 : AppThemeData.lynch500;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: dark ? AppThemeData.lynch950 : AppThemeData.lynch50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: dark ? AppThemeData.lynch800 : AppThemeData.lynch200),
      ),
      child: Row(
        children: [
          Icon(stat.icon, size: 18, color: muted),
          spaceW(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextCustom(
                  title: stat.label.tr,
                  fontSize: 11,
                  color: muted,
                  fontFamily: FontFamily.regular,
                  maxLine: 1,
                  textAlign: TextAlign.start,
                ),
                spaceH(height: 3),
                TextCustom(
                  title: stat.value,
                  fontSize: 14,
                  fontFamily: FontFamily.bold,
                  color: dark ? AppThemeData.primaryWhite : AppThemeData.lynch900,
                  maxLine: 2,
                  textAlign: TextAlign.start,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────── Product Tax ───────────────────────────

class _ProductTaxPanel extends StatelessWidget {
  final List<TaxModel> taxes;
  final String? price;
  final DarkThemeProvider themeChange;

  const _ProductTaxPanel({required this.taxes, required this.price, required this.themeChange});

  @override
  Widget build(BuildContext context) {
    final basePrice = double.tryParse(price ?? '0') ?? 0.0;
    double total = 0.0;
    final rows = <Widget>[];
    for (final t in taxes) {
      final rate = double.tryParse(t.value?.toString() ?? '0') ?? 0.0;
      final amount = t.isFix == true ? rate : (basePrice * rate / 100);
      total += amount;
      rows.add(_TaxRow(tax: t, computedAmount: amount, themeChange: themeChange));
    }

    return ContainerCustom(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            icon: Icons.receipt_long_outlined,
            title: "Product Tax (${taxes.length})",
            color: AppThemeData.primary500,
          ),
          spaceH(height: 14),
          LayoutBuilder(builder: (context, constraints) {
            final maxW = constraints.maxWidth;
            int cols;
            if (maxW >= 1100) {
              cols = 3;
            } else if (maxW >= 720) {
              cols = 2;
            } else {
              cols = 1;
            }
            const gap = 12.0;
            final tileW = (maxW - gap * (cols - 1)) / cols;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: rows
                  .map((r) => SizedBox(width: tileW, child: r))
                  .toList(),
            );
          }),
          if (basePrice > 0) ...[
            spaceH(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch200),
              ),
              child: Row(
                children: [
                  Icon(Icons.summarize_outlined, size: 16, color: themeChange.isDarkTheme() ? AppThemeData.lynch400 : AppThemeData.lynch500),
                  spaceW(width: 10),
                  Expanded(
                    child: TextCustom(
                      title: "Total tax on this item",
                      fontSize: 13,
                      fontFamily: FontFamily.medium,
                      textAlign: TextAlign.start,
                      color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch600,
                    ),
                  ),
                  TextCustom(
                    title: Constant.amountShow(amount: total.toStringAsFixed(2)),
                    fontSize: 14,
                    fontFamily: FontFamily.bold,
                    color: AppThemeData.primary500,
                    textAlign: TextAlign.end,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TaxRow extends StatelessWidget {
  final TaxModel tax;
  final double computedAmount;
  final DarkThemeProvider themeChange;

  const _TaxRow({required this.tax, required this.computedAmount, required this.themeChange});

  @override
  Widget build(BuildContext context) {
    final dark = themeChange.isDarkTheme();
    final muted = dark ? AppThemeData.lynch400 : AppThemeData.lynch500;
    final isFix = tax.isFix == true;
    final rateLabel = isFix
        ? Constant.amountShow(amount: tax.value ?? '0')
        : "${tax.value ?? '0'}%";

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: dark ? AppThemeData.lynch900 : AppThemeData.lynch50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: dark ? AppThemeData.lynch800 : AppThemeData.lynch200),
      ),
      child: Row(
        children: [
          Icon(Icons.percent_rounded, size: 18, color: muted),
          spaceW(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                TextCustom(
                  title: tax.name ?? "Tax",
                  fontSize: 14,
                  fontFamily: FontFamily.bold,
                  textAlign: TextAlign.start,
                  color: dark ? AppThemeData.primaryWhite : AppThemeData.lynch900,
                  maxLine: 1,
                ),
                spaceH(height: 2),
                TextCustom(
                  title: isFix ? "Fixed $rateLabel" : "Rate $rateLabel",
                  fontSize: 11,
                  color: muted,
                  fontFamily: FontFamily.regular,
                  textAlign: TextAlign.start,
                  maxLine: 1,
                ),
              ],
            ),
          ),
          TextCustom(
            title: Constant.amountShow(amount: computedAmount.toStringAsFixed(2)),
            fontSize: 14,
            fontFamily: FontFamily.bold,
            color: AppThemeData.primary500,
            textAlign: TextAlign.end,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────── Addons ───────────────────────────

class _AddonsPanel extends StatelessWidget {
  final List<AddonsModel> addons;
  final DarkThemeProvider themeChange;

  const _AddonsPanel({required this.addons, required this.themeChange});

  @override
  Widget build(BuildContext context) {
    return ContainerCustom(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(icon: Icons.extension_outlined, title: "Add Ons (${addons.length})", color: AppThemeData.green500),
          spaceH(height: 14),
          LayoutBuilder(builder: (context, constraints) {
            final maxW = constraints.maxWidth;
            int cols;
            if (maxW >= 1100) {
              cols = 3;
            } else if (maxW >= 720) {
              cols = 2;
            } else {
              cols = 1;
            }
            const gap = 12.0;
            final tileW = (maxW - gap * (cols - 1)) / cols;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: addons
                  .map((a) => SizedBox(
                        width: tileW,
                        child: _AddonRow(addon: a, themeChange: themeChange),
                      ))
                  .toList(),
            );
          }),
        ],
      ),
    );
  }
}

class _AddonRow extends StatelessWidget {
  final AddonsModel addon;
  final DarkThemeProvider themeChange;

  const _AddonRow({required this.addon, required this.themeChange});

  @override
  Widget build(BuildContext context) {
    final active = addon.inStock ?? true;
    final dark = themeChange.isDarkTheme();
    final muted = dark ? AppThemeData.lynch400 : AppThemeData.lynch500;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: dark ? AppThemeData.lynch950 : AppThemeData.lynch50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: dark ? AppThemeData.lynch800 : AppThemeData.lynch200),
      ),
      child: Row(
        children: [
          Icon(Icons.add_rounded, size: 16, color: active ? muted : AppThemeData.lynch500.withOpacity(0.5)),
          spaceW(width: 10),
          Expanded(
            child: TextCustom(
              title: addon.name ?? '',
              fontSize: 14,
              fontFamily: FontFamily.medium,
              color: active
                  ? (dark ? AppThemeData.primaryWhite : AppThemeData.lynch900)
                  : muted,
              textAlign: TextAlign.start,
              maxLine: 1,
            ),
          ),
          if (!active) ...[
            const SizedBox(width: 6),
            TextCustom(
              title: "Unavailable",
              fontSize: 11,
              color: muted,
              fontFamily: FontFamily.regular,
            ),
            const SizedBox(width: 8),
          ],
          TextCustom(
            title: Constant.amountShow(amount: addon.price ?? '0'),
            fontSize: 14,
            fontFamily: FontFamily.bold,
            color: AppThemeData.primary500,
            textAlign: TextAlign.end,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────── Variations ───────────────────────────

class _VariationsPanel extends StatelessWidget {
  final List<VariationModel> variations;
  final DarkThemeProvider themeChange;

  const _VariationsPanel({required this.variations, required this.themeChange});

  @override
  Widget build(BuildContext context) {
    return ContainerCustom(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(icon: Icons.tune, title: "Variations (${variations.length})", color: AppThemeData.primary500),
          spaceH(height: 14),
          LayoutBuilder(builder: (context, constraints) {
            final maxW = constraints.maxWidth;
            int cols;
            if (maxW >= 1200) {
              cols = 3;
            } else if (maxW >= 760) {
              cols = 2;
            } else {
              cols = 1;
            }
            const gap = 14.0;
            final tileW = (maxW - gap * (cols - 1)) / cols;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: variations
                  .map((v) => SizedBox(
                        width: tileW,
                        child: _VariationCard(variation: v, themeChange: themeChange),
                      ))
                  .toList(),
            );
          }),
        ],
      ),
    );
  }
}

class _VariationCard extends StatelessWidget {
  final VariationModel variation;
  final DarkThemeProvider themeChange;

  const _VariationCard({required this.variation, required this.themeChange});

  @override
  Widget build(BuildContext context) {
    final options = variation.optionList ?? [];
    final active = variation.inStock ?? true;
    final dark = themeChange.isDarkTheme();
    final muted = dark ? AppThemeData.lynch400 : AppThemeData.lynch500;
    final divider = dark ? AppThemeData.lynch800 : AppThemeData.lynch100;

    return Container(
      decoration: BoxDecoration(
        color: dark ? AppThemeData.lynch950 : AppThemeData.lynch50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: dark ? AppThemeData.lynch800 : AppThemeData.lynch200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextCustom(
                    title: variation.name ?? '',
                    fontFamily: FontFamily.bold,
                    fontSize: 14,
                    color: dark ? AppThemeData.primaryWhite : AppThemeData.lynch900,
                    textAlign: TextAlign.start,
                    maxLine: 1,
                  ),
                ),
                if (options.isNotEmpty)
                  TextCustom(
                    title: "${options.length} options",
                    fontSize: 11,
                    color: muted,
                    fontFamily: FontFamily.regular,
                  ),
                if (!active) ...[
                  const SizedBox(width: 8),
                  TextCustom(
                    title: "Unavailable",
                    fontSize: 11,
                    color: muted,
                    fontFamily: FontFamily.regular,
                  ),
                ],
              ],
            ),
          ),
          Divider(height: 1, color: divider),
          ...options.asMap().entries.map((entry) {
            final i = entry.key;
            final o = entry.value;
            final last = i == options.length - 1;
            return Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              decoration: BoxDecoration(
                border: last ? null : Border(bottom: BorderSide(color: divider)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextCustom(
                      title: o.name ?? '',
                      fontSize: 13,
                      fontFamily: FontFamily.regular,
                      color: dark ? AppThemeData.lynch200 : AppThemeData.lynch700,
                      textAlign: TextAlign.start,
                    ),
                  ),
                  TextCustom(
                    title: Constant.amountShow(amount: o.price ?? '0'),
                    fontSize: 13,
                    fontFamily: FontFamily.bold,
                    color: AppThemeData.primary500,
                    textAlign: TextAlign.end,
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ─────────────────────────── Shared bits ───────────────────────────

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;

  const _SectionHeader({required this.icon, required this.title, required this.color});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return Row(
      children: [
        Icon(icon, size: 18, color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch600),
        spaceW(width: 10),
        TextCustom(
          title: title.tr,
          fontSize: 15,
          fontFamily: FontFamily.bold,
          textAlign: TextAlign.start,
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color textColor;
  final IconData? icon;

  const _Badge({required this.label, required this.bg, required this.textColor, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: textColor),
            const SizedBox(width: 4),
          ],
          TextCustom(
            title: label.tr,
            fontSize: 11,
            color: textColor,
            fontFamily: FontFamily.bold,
          ),
        ],
      ),
    );
  }
}

class _FoodTypeBadge extends StatelessWidget {
  final String foodType;
  const _FoodTypeBadge({required this.foodType});

  @override
  Widget build(BuildContext context) {
    final isVeg = foodType == "Veg";
    final isNonVeg = foodType == "Non veg";
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isVeg || !isNonVeg)
            SvgPicture.asset("assets/icons/ic_food_type.svg", height: 14, width: 14),
          if (!isVeg && !isNonVeg && foodType == "Both") const SizedBox(width: 2),
          if (isNonVeg || foodType == "Both")
            SvgPicture.asset(
              "assets/icons/ic_food_type.svg",
              colorFilter: const ColorFilter.mode(AppThemeData.red500, BlendMode.srcIn),
              height: 14,
              width: 14,
            ),
          const SizedBox(width: 6),
          TextCustom(
            title: foodType.isEmpty ? "—" : foodType,
            fontSize: 11,
            fontFamily: FontFamily.bold,
            color: AppThemeData.lynch700,
          ),
        ],
      ),
    );
  }
}

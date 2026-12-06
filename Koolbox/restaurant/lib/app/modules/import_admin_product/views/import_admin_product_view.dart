// ignore_for_file: deprecated_member_use, depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/app/models/product_model.dart';
import 'package:restaurant/app/models/tax_model.dart';
import 'package:restaurant/app/modules/import_admin_product/controllers/import_admin_product_controller.dart';
import 'package:restaurant/app/widget/global_widgets.dart';
import 'package:restaurant/app/widget/network_image_widget.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/themes/app_fonts.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/themes/responsive.dart';
import 'package:restaurant/utils/dark_theme_provider.dart';

/// Multi-select picker for admin-curated products. Tick items, then tap the
/// sticky bottom bar to import all selected into this vendor's menu in one go.
/// Tapping the "Details" chip on any card opens a full-detail bottom sheet.
class ImportAdminProductView extends StatelessWidget {
  const ImportAdminProductView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final controller = Get.put(ImportAdminProductController());

    return Container(
      width: Responsive.width(100, context),
      height: Responsive.height(100, context),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          stops: const [0.1, 0.3],
          colors: themeChange.isDarkTheme()
              ? const [Color(0xff180202), Color(0xff1C1C22)]
              : const [Color(0xffFDE7E7), Color(0xffFAFAFA)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back,
                color: themeChange.isDarkTheme()
                    ? AppThemeData.grey100
                    : AppThemeData.grey900),
            onPressed: () => Get.back(),
          ),
          title: TextCustom(
            title: "Import from Admin Products".tr,
            fontFamily: FontFamily.bold,
            fontSize: 18,
          ),
          actions: [
            Obx(() => controller.selectedIds.isEmpty
                ? const SizedBox.shrink()
                : TextButton(
                    onPressed: controller.clearSelection,
                    child: TextCustom(
                      title: "Clear".tr,
                      fontFamily: FontFamily.medium,
                      color: AppThemeData.primary300,
                    ),
                  )),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: paddingEdgeInsets(horizontal: 16, vertical: 8),
              child:
                  _SearchBar(controller: controller, themeChange: themeChange),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (controller.products.isEmpty) {
                  return _EmptyState(
                      themeChange: themeChange,
                      hasSearch: controller.searchQuery.value.isNotEmpty);
                }
                return ListView.builder(
                  padding: EdgeInsets.fromLTRB(
                      16, 8, 16, controller.selectedIds.isEmpty ? 16 : 96),
                  itemCount: controller.products.length,
                  itemBuilder: (context, index) {
                    final product = controller.products[index];
                    final id = product.id ?? '';
                    return _ProductCard(
                      product: product,
                      themeChange: themeChange,
                      isSelected: controller.isSelected(id),
                      onToggle: () => controller.toggleSelected(id),
                      onInfoTap: () => _showDetailsSheet(
                          context, product, controller, themeChange),
                    );
                  },
                );
              }),
            ),
          ],
        ),
        bottomNavigationBar: Obx(() {
          if (controller.selectedIds.isEmpty) return const SizedBox.shrink();
          return _BulkImportBar(
              controller: controller, themeChange: themeChange);
        }),
      ),
    );
  }

  void _showDetailsSheet(
    BuildContext context,
    ProductModel product,
    ImportAdminProductController controller,
    DarkThemeProvider themeChange,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ProductDetailsSheet(
        product: product,
        controller: controller,
        themeChange: themeChange,
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final ImportAdminProductController controller;
  final DarkThemeProvider themeChange;

  const _SearchBar({required this.controller, required this.themeChange});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller.searchController,
      onChanged: controller.onSearchChanged,
      style: TextStyle(
        color: themeChange.isDarkTheme()
            ? AppThemeData.grey200
            : AppThemeData.grey800,
        fontFamily: FontFamily.regular,
        fontSize: 14,
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: themeChange.isDarkTheme()
            ? AppThemeData.grey900
            : AppThemeData.grey50,
        hintText: "Search admin products...".tr,
        hintStyle: TextStyle(
            color: AppThemeData.grey500,
            fontFamily: FontFamily.regular,
            fontSize: 14),
        prefixIcon: Padding(
          padding: const EdgeInsets.all(14),
          child: SvgPicture.asset(
            "assets/icons/ic_search.svg",
            color: themeChange.isDarkTheme()
                ? AppThemeData.grey200
                : AppThemeData.grey800,
            height: 18,
            width: 18,
          ),
        ),
        suffixIcon: Obx(() => controller.searchQuery.value.isEmpty
            ? const SizedBox.shrink()
            : IconButton(
                icon: const Icon(Icons.clear, size: 18),
                onPressed: controller.clearSearch,
              )),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
              color: themeChange.isDarkTheme()
                  ? AppThemeData.grey600
                  : AppThemeData.grey400,
              width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
              color: themeChange.isDarkTheme()
                  ? AppThemeData.grey600
                  : AppThemeData.grey400,
              width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppThemeData.primary300, width: 1.2),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final DarkThemeProvider themeChange;
  final bool hasSearch;

  const _EmptyState({required this.themeChange, required this.hasSearch});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inventory_2_outlined,
                size: 64, color: AppThemeData.grey500),
            spaceH(height: 12),
            TextCustom(
              title: hasSearch
                  ? "No matching admin products.".tr
                  : "No admin products available yet.".tr,
              fontFamily: FontFamily.medium,
              fontSize: 16,
              textAlign: TextAlign.center,
            ),
            spaceH(height: 6),
            TextCustom(
              title: hasSearch
                  ? "Try a different search.".tr
                  : "Ask your admin to add items to the catalog.".tr,
              fontSize: 13,
              color: AppThemeData.grey500,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final ProductModel product;
  final DarkThemeProvider themeChange;
  final bool isSelected;
  final VoidCallback onToggle;
  final VoidCallback onInfoTap;

  const _ProductCard({
    required this.product,
    required this.themeChange,
    required this.isSelected,
    required this.onToggle,
    required this.onInfoTap,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor =
        themeChange.isDarkTheme() ? AppThemeData.grey900 : AppThemeData.grey50;
    final borderColor = isSelected
        ? AppThemeData.primary300
        : (themeChange.isDarkTheme()
            ? AppThemeData.grey800
            : AppThemeData.grey400);

    final addonsCount = product.addonsList?.length ?? 0;
    final variationsCount = product.variationList?.length ?? 0;
    final discountInfo = _discountInfo(product);

    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: isSelected ? 1.6 : 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black
                  .withOpacity(themeChange.isDarkTheme() ? 0.3 : 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: NetworkImageWidget(
                      imageUrl: product.productImage.toString(),
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                    ),
                  ),
                  if (discountInfo != null)
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppThemeData.primary300,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: TextCustom(
                          title: discountInfo.badgeText,
                          color: Colors.white,
                          fontSize: 10,
                          fontFamily: FontFamily.bold,
                        ),
                      ),
                    ),
                  if (product.inStock == false)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.55),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: TextCustom(
                          title: "Out of stock".tr,
                          color: Colors.white,
                          fontSize: 11,
                          fontFamily: FontFamily.bold,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              spaceW(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Constant.showFoodType(
                            name: product.foodType.toString()),
                        if ((product.itemTag ?? '').isNotEmpty) ...[
                          spaceW(width: 6),
                          Flexible(child: _TagPill(label: product.itemTag!)),
                        ],
                        const Spacer(),
                        _SelectCheckbox(
                            isSelected: isSelected, onToggle: onToggle),
                      ],
                    ),
                    spaceH(height: 6),
                    TextCustom(
                      title: product.productName ?? '',
                      fontFamily: FontFamily.bold,
                      fontSize: 15,
                      maxLine: 1,
                      textAlign: TextAlign.start,
                    ),
                    spaceH(height: 2),
                    if ((product.description ?? '').isNotEmpty)
                      TextCustom(
                        title: product.description!,
                        fontSize: 12,
                        color: AppThemeData.grey500,
                        maxLine: 2,
                        textAlign: TextAlign.start,
                      ),
                    spaceH(height: 6),
                    _PriceRow(
                        discountInfo: discountInfo,
                        rawPrice: product.price ?? '0'),
                    spaceH(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if ((product.categoryModel?.categoryName ?? '')
                            .isNotEmpty)
                          _MetaChip(
                            icon: Icons.category_outlined,
                            label: [
                              product.categoryModel?.categoryName ?? '',
                              if ((product.subCategoryModel?.subCategoryName ??
                                      '')
                                  .isNotEmpty)
                                product.subCategoryModel!.subCategoryName!,
                            ].join(' › '),
                          ),
                        if ((product.preparationTime ?? '').isNotEmpty)
                          _MetaChip(
                              icon: Icons.timer_outlined,
                              label: "${product.preparationTime} min"),
                        if (addonsCount > 0)
                          _MetaChip(
                              icon: Icons.extension_outlined,
                              label: "$addonsCount addons"),
                        if (variationsCount > 0)
                          _MetaChip(
                              icon: Icons.tune,
                              label: "$variationsCount variations"),
                        InkWell(
                          onTap: onInfoTap,
                          borderRadius: BorderRadius.circular(6),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 2),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.info_outline,
                                    size: 14, color: AppThemeData.primary300),
                                const SizedBox(width: 4),
                                TextCustom(
                                  title: "Details".tr,
                                  fontSize: 12,
                                  fontFamily: FontFamily.medium,
                                  color: AppThemeData.primary300,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _DiscountInfo? _discountInfo(ProductModel p) {
    final price = double.tryParse(p.price ?? '');
    final discount = double.tryParse(p.discount ?? '');
    if (price == null || discount == null || discount <= 0) return null;
    if (p.discountType == 'Fixed') {
      if (discount >= price) return null;
      return _DiscountInfo(
          finalPrice: price - discount,
          originalPrice: price,
          badgeText: "₹${discount.toInt()} off");
    }
    if (p.discountType == 'Percentage') {
      if (discount >= 100) return null;
      final finalPrice = price - (price * discount / 100);
      return _DiscountInfo(
          finalPrice: finalPrice,
          originalPrice: price,
          badgeText: "${discount.toInt()}% off");
    }
    return null;
  }
}

class _DiscountInfo {
  final double finalPrice;
  final double originalPrice;
  final String badgeText;
  _DiscountInfo(
      {required this.finalPrice,
      required this.originalPrice,
      required this.badgeText});
}

class _PriceRow extends StatelessWidget {
  final _DiscountInfo? discountInfo;
  final String rawPrice;

  const _PriceRow({required this.discountInfo, required this.rawPrice});

  @override
  Widget build(BuildContext context) {
    if (discountInfo == null) {
      return TextCustom(
        title: Constant.amountShow(amount: rawPrice),
        fontFamily: FontFamily.bold,
        fontSize: 16,
        color: AppThemeData.primary300,
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        TextCustom(
          title: Constant.amountShow(
              amount: discountInfo!.finalPrice.toStringAsFixed(0)),
          fontFamily: FontFamily.bold,
          fontSize: 16,
          color: AppThemeData.primary300,
        ),
        spaceW(width: 6),
        Text(
          Constant.amountShow(
              amount: discountInfo!.originalPrice.toStringAsFixed(0)),
          style: TextStyle(
            fontFamily: FontFamily.regular,
            fontSize: 12,
            color: AppThemeData.grey500,
            decoration: TextDecoration.lineThrough,
          ),
        ),
      ],
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppThemeData.grey500),
        const SizedBox(width: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 180),
          child: TextCustom(
            title: label,
            fontSize: 12,
            color: AppThemeData.grey500,
            maxLine: 1,
            textAlign: TextAlign.start,
          ),
        ),
      ],
    );
  }
}

class _TagPill extends StatelessWidget {
  final String label;

  const _TagPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppThemeData.secondary300.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: TextCustom(
        title: label,
        fontSize: 10,
        fontFamily: FontFamily.bold,
        color: AppThemeData.secondary300,
        maxLine: 1,
      ),
    );
  }
}

class _SelectCheckbox extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onToggle;

  const _SelectCheckbox({required this.isSelected, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(6),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: isSelected ? AppThemeData.primary300 : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? AppThemeData.primary300 : AppThemeData.grey500,
            width: 1.6,
          ),
        ),
        child: isSelected
            ? const Icon(Icons.check, size: 16, color: Colors.white)
            : const SizedBox.shrink(),
      ),
    );
  }
}

class _BulkImportBar extends StatelessWidget {
  final ImportAdminProductController controller;
  final DarkThemeProvider themeChange;

  const _BulkImportBar({required this.controller, required this.themeChange});

  @override
  Widget build(BuildContext context) {
    final bg =
        themeChange.isDarkTheme() ? AppThemeData.grey900 : AppThemeData.grey50;
    return Container(
      decoration: BoxDecoration(
        color: bg,
        border: Border(
          top: BorderSide(
              color: themeChange.isDarkTheme()
                  ? AppThemeData.grey800
                  : AppThemeData.grey400,
              width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              Obx(() => TextCustom(
                    title: "${controller.selectedIds.length} selected".tr,
                    fontFamily: FontFamily.medium,
                    fontSize: 14,
                  )),
              const Spacer(),
              Obx(() => InkWell(
                    onTap: controller.isImporting.value
                        ? null
                        : () {
                            if (controller.selectedIds.isEmpty) return;
                            // In product-wise mode, ask the user to pick
                            // taxes before actually importing.
                            if (Constant.taxMode == 'product_wise') {
                              _showImportTaxDialog(
                                  context, controller, themeChange);
                            } else {
                              controller.importSelected();
                            }
                          },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: controller.isImporting.value
                            ? AppThemeData.primary300.withOpacity(0.6)
                            : AppThemeData.primary300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (controller.isImporting.value)
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          else
                            const Icon(Icons.download_outlined,
                                color: Colors.white, size: 18),
                          const SizedBox(width: 8),
                          TextCustom(
                            title: controller.isImporting.value
                                ? "Importing...".tr
                                : "Import ${controller.selectedIds.length} item(s)"
                                    .tr,
                            color: Colors.white,
                            fontFamily: FontFamily.medium,
                            fontSize: 14,
                          ),
                        ],
                      ),
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-detail sheet — launched from the Details chip on a card. Shows the
/// complete admin product (hero image, description, price breakdown, addons,
/// variations, metadata tiles) and a select/unselect action at the bottom.
class _ProductDetailsSheet extends StatelessWidget {
  final ProductModel product;
  final ImportAdminProductController controller;
  final DarkThemeProvider themeChange;

  const _ProductDetailsSheet(
      {required this.product,
      required this.controller,
      required this.themeChange});

  @override
  Widget build(BuildContext context) {
    final bg =
        themeChange.isDarkTheme() ? AppThemeData.grey900 : AppThemeData.grey50;
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 6),
                child: Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppThemeData.grey400,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [
                    _Hero(product: product),
                    spaceH(height: 14),
                    Row(
                      children: [
                        Constant.showFoodType(
                            name: product.foodType.toString()),
                        if ((product.itemTag ?? '').isNotEmpty) ...[
                          spaceW(width: 8),
                          _TagPill(label: product.itemTag!),
                        ],
                        const Spacer(),
                        _StockPill(inStock: product.inStock ?? true),
                      ],
                    ),
                    spaceH(height: 10),
                    TextCustom(
                      title: product.productName ?? '',
                      fontFamily: FontFamily.bold,
                      fontSize: 20,
                      textAlign: TextAlign.start,
                    ),
                    spaceH(height: 6),
                    if ((product.description ?? '').isNotEmpty)
                      TextCustom(
                        title: product.description!,
                        fontSize: 13,
                        color: AppThemeData.grey500,
                        textAlign: TextAlign.start,
                      ),
                    spaceH(height: 14),
                    _PriceBlock(product: product, themeChange: themeChange),
                    spaceH(height: 14),
                    _MetaGrid(product: product, themeChange: themeChange),
                    if ((product.addonsList ?? []).isNotEmpty) ...[
                      spaceH(height: 18),
                      _SectionHeader(
                          icon: Icons.extension_outlined, title: "Addons".tr),
                      spaceH(height: 8),
                      ..._buildAddonList(product),
                    ],
                    if ((product.variationList ?? []).isNotEmpty) ...[
                      spaceH(height: 18),
                      _SectionHeader(icon: Icons.tune, title: "Variations".tr),
                      spaceH(height: 8),
                      ..._buildVariationList(product),
                    ],
                    spaceH(height: 24),
                  ],
                ),
              ),
              _DetailsActionBar(
                  product: product,
                  controller: controller,
                  themeChange: themeChange),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildAddonList(ProductModel p) {
    return p.addonsList!.map((a) {
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: themeChange.isDarkTheme()
              ? AppThemeData.grey1000
              : AppThemeData.grey100,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextCustom(
                title: a.name ?? '',
                fontFamily: FontFamily.medium,
                fontSize: 14,
              ),
            ),
            TextCustom(
              title: Constant.amountShow(amount: a.price ?? '0'),
              fontFamily: FontFamily.bold,
              fontSize: 13,
              color: AppThemeData.primary300,
            ),
            if (a.inStock == false) ...[
              spaceW(width: 8),
              Icon(Icons.block, size: 14, color: AppThemeData.grey500),
            ],
          ],
        ),
      );
    }).toList();
  }

  List<Widget> _buildVariationList(ProductModel p) {
    return p.variationList!.map((v) {
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: themeChange.isDarkTheme()
              ? AppThemeData.grey1000
              : AppThemeData.grey100,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: themeChange.isDarkTheme()
                  ? AppThemeData.grey800
                  : AppThemeData.grey400),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextCustom(
                    title: v.name ?? '',
                    fontFamily: FontFamily.bold,
                    fontSize: 14,
                  ),
                ),
                if (v.inStock == false)
                  Icon(Icons.block, size: 14, color: AppThemeData.grey500),
              ],
            ),
            if ((v.optionList ?? []).isNotEmpty) ...[
              spaceH(height: 6),
              ...v.optionList!.map((o) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                              color: AppThemeData.primary300,
                              shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                            child:
                                TextCustom(title: o.name ?? '', fontSize: 13)),
                        TextCustom(
                          title: Constant.amountShow(amount: o.price ?? '0'),
                          fontSize: 13,
                          fontFamily: FontFamily.medium,
                        ),
                      ],
                    ),
                  )),
            ],
          ],
        ),
      );
    }).toList();
  }
}

class _Hero extends StatelessWidget {
  final ProductModel product;
  const _Hero({required this.product});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: NetworkImageWidget(
        imageUrl: product.productImage.toString(),
        width: Responsive.width(100, context),
        height: 200,
        fit: BoxFit.cover,
      ),
    );
  }
}

class _StockPill extends StatelessWidget {
  final bool inStock;
  const _StockPill({required this.inStock});

  @override
  Widget build(BuildContext context) {
    final color = inStock ? const Color(0xff16A34A) : AppThemeData.grey500;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(inStock ? Icons.check_circle : Icons.block,
              size: 12, color: color),
          const SizedBox(width: 4),
          TextCustom(
            title: inStock ? "In stock".tr : "Out of stock".tr,
            fontSize: 11,
            fontFamily: FontFamily.bold,
            color: color,
          ),
        ],
      ),
    );
  }
}

class _PriceBlock extends StatelessWidget {
  final ProductModel product;
  final DarkThemeProvider themeChange;

  const _PriceBlock({required this.product, required this.themeChange});

  @override
  Widget build(BuildContext context) {
    final price = double.tryParse(product.price ?? '');
    final discount = double.tryParse(product.discount ?? '');
    double? finalPrice;
    String? discountLabel;
    if (price != null && discount != null && discount > 0) {
      if (product.discountType == 'Fixed' && discount < price) {
        finalPrice = price - discount;
        discountLabel = "₹${discount.toInt()} off";
      } else if (product.discountType == 'Percentage' && discount < 100) {
        finalPrice = price - (price * discount / 100);
        discountLabel = "${discount.toInt()}% off";
      }
    }

    final bg = themeChange.isDarkTheme()
        ? AppThemeData.grey1000
        : AppThemeData.grey100;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextCustom(
                  title: "Price".tr, fontSize: 12, color: AppThemeData.grey500),
              spaceH(height: 2),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  TextCustom(
                    title: Constant.amountShow(
                        amount: (finalPrice ?? price ?? 0).toStringAsFixed(0)),
                    fontFamily: FontFamily.bold,
                    fontSize: 22,
                    color: AppThemeData.primary300,
                  ),
                  if (finalPrice != null) ...[
                    spaceW(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        Constant.amountShow(amount: price!.toStringAsFixed(0)),
                        style: TextStyle(
                          fontFamily: FontFamily.regular,
                          fontSize: 13,
                          color: AppThemeData.grey500,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const Spacer(),
          if (discountLabel != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppThemeData.primary300,
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextCustom(
                  title: discountLabel,
                  color: Colors.white,
                  fontSize: 12,
                  fontFamily: FontFamily.bold),
            ),
        ],
      ),
    );
  }
}

class _MetaGrid extends StatelessWidget {
  final ProductModel product;
  final DarkThemeProvider themeChange;

  const _MetaGrid({required this.product, required this.themeChange});

  @override
  Widget build(BuildContext context) {
    final tiles = <_MetaTileData>[
      if ((product.categoryModel?.categoryName ?? '').isNotEmpty)
        _MetaTileData(
            icon: Icons.category_outlined,
            label: "Category".tr,
            value: product.categoryModel?.categoryName ?? ''),
      if ((product.subCategoryModel?.subCategoryName ?? '').isNotEmpty)
        _MetaTileData(
            icon: Icons.subdirectory_arrow_right,
            label: "Sub-category".tr,
            value: product.subCategoryModel?.subCategoryName ?? ''),
      if ((product.preparationTime ?? '').isNotEmpty)
        _MetaTileData(
            icon: Icons.timer_outlined,
            label: "Prep time".tr,
            value: "${product.preparationTime} min"),
      if ((product.maxQuantity ?? '').isNotEmpty)
        _MetaTileData(
            icon: Icons.shopping_basket_outlined,
            label: "Max qty".tr,
            value: product.maxQuantity ?? ''),
    ];

    if (tiles.isEmpty) return const SizedBox.shrink();

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 3.2,
      children: tiles
          .map((t) => _MetaTile(data: t, themeChange: themeChange))
          .toList(),
    );
  }
}

class _MetaTileData {
  final IconData icon;
  final String label;
  final String value;
  _MetaTileData({required this.icon, required this.label, required this.value});
}

class _MetaTile extends StatelessWidget {
  final _MetaTileData data;
  final DarkThemeProvider themeChange;

  const _MetaTile({required this.data, required this.themeChange});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: themeChange.isDarkTheme()
            ? AppThemeData.grey1000
            : AppThemeData.grey100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(data.icon, size: 16, color: AppThemeData.primary300),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextCustom(
                    title: data.label,
                    fontSize: 10,
                    color: AppThemeData.grey500,
                    maxLine: 1),
                TextCustom(
                    title: data.value,
                    fontSize: 13,
                    fontFamily: FontFamily.medium,
                    maxLine: 1),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppThemeData.primary300),
        const SizedBox(width: 8),
        TextCustom(title: title, fontFamily: FontFamily.bold, fontSize: 15),
      ],
    );
  }
}

class _DetailsActionBar extends StatelessWidget {
  final ProductModel product;
  final ImportAdminProductController controller;
  final DarkThemeProvider themeChange;

  const _DetailsActionBar(
      {required this.product,
      required this.controller,
      required this.themeChange});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: themeChange.isDarkTheme()
            ? AppThemeData.grey900
            : AppThemeData.grey50,
        border: Border(
            top: BorderSide(
                color: themeChange.isDarkTheme()
                    ? AppThemeData.grey800
                    : AppThemeData.grey400)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Obx(() {
            final id = product.id ?? '';
            final isSelected = controller.isSelected(id);
            return Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      side: BorderSide(color: AppThemeData.grey500),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: TextCustom(
                        title: "Close".tr, fontFamily: FontFamily.medium),
                  ),
                ),
                spaceW(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: isSelected
                          ? AppThemeData.grey600
                          : AppThemeData.primary300,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: Icon(
                        isSelected
                            ? Icons.check_box_rounded
                            : Icons.check_box_outline_blank,
                        color: Colors.white,
                        size: 18),
                    label: TextCustom(
                      title: isSelected ? "Selected".tr : "Select".tr,
                      color: Colors.white,
                      fontFamily: FontFamily.medium,
                    ),
                    onPressed: () => controller.toggleSelected(id),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Pre-import tax picker — only reached when Constant.taxMode == "product_wise".
// Lets the restaurant choose which product-wise taxes (admin-defined) will be
// stamped onto every imported product copy.
// ─────────────────────────────────────────────────────────────────────────

void _showImportTaxDialog(
  BuildContext context,
  ImportAdminProductController controller,
  DarkThemeProvider themeChange,
) {
  // Clear any leftover selection from a previous dialog open.
  controller.resetPendingTaxes();
  showDialog(
    context: context,
    builder: (dialogCtx) {
      final isDark = themeChange.isDarkTheme();
      return Dialog(
        backgroundColor: isDark ? AppThemeData.grey1000 : AppThemeData.grey50,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Obx(() {
              final options = controller.taxOptions;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppThemeData.primary500.withOpacity(0.35)
                              : AppThemeData.primary50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.sell_outlined,
                            size: 18, color: AppThemeData.primary500),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextCustom(
                              title: "Select Taxes for Import".tr,
                              fontFamily: FontFamily.bold,
                              fontSize: 16,
                            ),
                            TextCustom(
                              title:
                                  "${controller.selectedIds.length} ${"products will be imported.".tr}",
                              fontSize: 12,
                              color: isDark
                                  ? AppThemeData.grey400
                                  : AppThemeData.grey600,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (options.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppThemeData.grey900
                            : AppThemeData.grey100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: TextCustom(
                        title:
                            "No product-wise taxes available. Ask admin to add some, or import without tax."
                                .tr,
                        fontSize: 13,
                        color: isDark
                            ? AppThemeData.grey300
                            : AppThemeData.grey700,
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: options.map<Widget>((TaxModel tax) {
                        final isSelected =
                            controller.pendingTaxes.any((t) => t.id == tax.id);
                        final label = tax.isFix == true
                            ? "${tax.name ?? ''} (${tax.value ?? '0'})"
                            : "${tax.name ?? ''} (${tax.value ?? '0'}%)";
                        return FilterChip(
                          label: Text(label),
                          selected: isSelected,
                          onSelected: (_) => controller.togglePendingTax(tax),
                          selectedColor: AppThemeData.primary100,
                          checkmarkColor: AppThemeData.primary500,
                          backgroundColor: isDark
                              ? AppThemeData.grey900
                              : AppThemeData.grey100,
                          labelStyle: TextStyle(
                            color: isSelected
                                ? AppThemeData.primary500
                                : (isDark
                                    ? AppThemeData.grey200
                                    : AppThemeData.grey800),
                            fontFamily: FontFamily.medium,
                          ),
                          side: BorderSide(
                            color: isSelected
                                ? AppThemeData.primary300
                                : (isDark
                                    ? AppThemeData.grey800
                                    : AppThemeData.grey300),
                          ),
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 8),
                  TextCustom(
                    title:
                        "Tip: leave all unselected to import without any tax."
                            .tr,
                    fontSize: 11,
                    color: isDark ? AppThemeData.grey500 : AppThemeData.grey600,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: controller.isImporting.value
                            ? null
                            : () {
                                controller.resetPendingTaxes();
                                Navigator.of(dialogCtx).pop();
                              },
                        child: Text("Cancel".tr),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: controller.isImporting.value
                            ? null
                            : () async {
                                Navigator.of(dialogCtx).pop();
                                await controller.importSelected();
                              },
                        icon: const Icon(Icons.download_outlined, size: 16),
                        label: Text("Import".tr),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppThemeData.primary300,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }),
          ),
        ),
      );
    },
  );
}

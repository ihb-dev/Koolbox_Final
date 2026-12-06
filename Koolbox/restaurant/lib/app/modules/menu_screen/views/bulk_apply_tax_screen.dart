// ignore_for_file: deprecated_member_use

// Bulk apply / change tax screen.
//
// Reached from the menu screen AppBar when the global tax mode is
// "product_wise". Lists the restaurant's products with a checkbox per row so
// the owner can multi-select items and then apply (or replace) a tax on all
// of them at once. Uses the same product_wise tax pool admin defined in
// country_tax.
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/app/models/product_model.dart';
import 'package:restaurant/app/models/tax_model.dart';
import 'package:restaurant/app/widget/network_image_widget.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant/show_toast_dialogue.dart';
import 'package:restaurant/themes/app_fonts.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/utils/dark_theme_provider.dart';
import 'package:restaurant/utils/fire_store_utils.dart';

class BulkApplyTaxScreen extends StatelessWidget {
  const BulkApplyTaxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder<BulkApplyTaxController>(
      init: BulkApplyTaxController(),
      builder: (controller) => Obx(() {
        final isDark = themeChange.isDarkTheme();
        final int count = controller.selectedIds.length;
        return Scaffold(
          backgroundColor: isDark ? AppThemeData.grey1000 : AppThemeData.grey50,
          appBar: AppBar(
            title: TextCustom(
              title: "Apply Tax to Products".tr,
              fontFamily: FontFamily.bold,
              fontSize: 18,
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [
              // Select-all / clear toggle.
              TextButton(
                onPressed: controller.products.isEmpty
                    ? null
                    : () {
                        if (controller.isAllSelected) {
                          controller.clearSelection();
                        } else {
                          controller.selectAll();
                        }
                      },
                child: TextCustom(
                  title:
                      controller.isAllSelected ? "Clear".tr : "Select All".tr,
                  color: AppThemeData.primary300,
                  fontFamily: FontFamily.medium,
                ),
              ),
            ],
          ),
          body: controller.isLoading.value
              ? Constant.loader()
              : controller.products.isEmpty
                  ? Center(
                      child: TextCustom(
                        title: "No products to apply tax to.".tr,
                        color: isDark
                            ? AppThemeData.grey300
                            : AppThemeData.grey700,
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                      itemCount: controller.products.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final p = controller.products[i];
                        final selected = controller.selectedIds.contains(p.id);
                        return _ProductRow(
                          product: p,
                          selected: selected,
                          isDark: isDark,
                          onTap: () => controller.toggleSelection(p.id),
                        );
                      },
                    ),
          bottomNavigationBar: _BottomActionBar(
            count: count,
            isDark: isDark,
            enabled: count > 0 && !controller.isApplying.value,
            isApplying: controller.isApplying.value,
            onApply: () => _showApplyDialog(context, controller, themeChange),
          ),
        );
      }),
    );
  }

  void _showApplyDialog(BuildContext context, BulkApplyTaxController controller,
      DarkThemeProvider themeChange) {
    showDialog(
      context: context,
      builder: (dialogCtx) =>
          _ApplyTaxDialog(controller: controller, themeChange: themeChange),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Controller
// ─────────────────────────────────────────────────────────────────────────

class BulkApplyTaxController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxBool isApplying = false.obs;
  final RxList<ProductModel> products = <ProductModel>[].obs;
  final RxSet<String> selectedIds = <String>{}.obs;
  final RxList<TaxModel> taxOptions = <TaxModel>[].obs;
  // Taxes picked in the Apply dialog before confirming.
  final RxList<TaxModel> pendingTaxes = <TaxModel>[].obs;

  bool get isAllSelected =>
      products.isNotEmpty && selectedIds.length == products.length;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    try {
      isLoading.value = true;
      final vendorId = Constant.vendorModel?.id;
      if (vendorId == null) return;
      final list = await FireStoreUtils.getProductList(vendorId);
      if (list != null) products.assignAll(list);
      taxOptions.assignAll(await FireStoreUtils.getProductWiseTaxList());
    } finally {
      isLoading.value = false;
    }
  }

  void toggleSelection(String? id) {
    if (id == null) return;
    if (selectedIds.contains(id)) {
      selectedIds.remove(id);
    } else {
      selectedIds.add(id);
    }
  }

  void selectAll() {
    selectedIds.assignAll(products.map((p) => p.id).whereType<String>());
  }

  void clearSelection() => selectedIds.clear();

  void togglePendingTax(TaxModel tax) {
    if (pendingTaxes.any((t) => t.id == tax.id)) {
      pendingTaxes.removeWhere((t) => t.id == tax.id);
    } else {
      pendingTaxes.add(tax);
    }
  }

  void resetPendingTaxes() => pendingTaxes.clear();

  // Overwrites the taxes field on every selected product with pendingTaxes.
  // Pass empty list to clear taxes from the selection.
  Future<bool> applyToSelected() async {
    if (selectedIds.isEmpty) return false;
    try {
      isApplying.value = true;
      final replacement =
          pendingTaxes.isEmpty ? null : List<TaxModel>.from(pendingTaxes);
      for (final p in products.where((p) => selectedIds.contains(p.id))) {
        p.taxes = replacement;
        await FireStoreUtils.updateProduct(p);
      }
      ShowToastDialog.toast(
          "Taxes applied to ${selectedIds.length} product(s).".tr);
      selectedIds.clear();
      pendingTaxes.clear();
      return true;
    } catch (e) {
      ShowToastDialog.toast("Failed to apply taxes.".tr);
      return false;
    } finally {
      isApplying.value = false;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Product row with checkbox
// ─────────────────────────────────────────────────────────────────────────

class _ProductRow extends StatelessWidget {
  final ProductModel product;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  const _ProductRow({
    required this.product,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected
              ? (isDark
                  ? AppThemeData.primary500.withOpacity(0.25)
                  : AppThemeData.primary100.withOpacity(0.35))
              : (isDark ? AppThemeData.grey900 : AppThemeData.grey100),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? AppThemeData.primary300
                : (isDark ? AppThemeData.grey800 : AppThemeData.grey200),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            // Checkbox visual.
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: selected ? AppThemeData.primary300 : Colors.transparent,
                border: Border.all(
                  color: selected
                      ? AppThemeData.primary300
                      : (isDark ? AppThemeData.grey400 : AppThemeData.grey500),
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: selected
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            NetworkImageWidget(
              imageUrl: product.productImage ?? '',
              width: 56,
              height: 56,
              borderRadius: 8,
              fit: BoxFit.cover,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextCustom(
                    title: product.productName ?? '',
                    fontSize: 15,
                    fontFamily: FontFamily.medium,
                    color: isDark ? AppThemeData.grey50 : AppThemeData.grey1000,
                    maxLine: 1,
                    textOverflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  TextCustom(
                    title: Constant.amountShow(amount: product.price ?? '0'),
                    fontSize: 13,
                    color: isDark ? AppThemeData.grey400 : AppThemeData.grey600,
                  ),
                  const SizedBox(height: 4),
                  _CurrentTaxesPreview(taxes: product.taxes, isDark: isDark),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrentTaxesPreview extends StatelessWidget {
  final List<TaxModel>? taxes;
  final bool isDark;
  const _CurrentTaxesPreview({required this.taxes, required this.isDark});

  @override
  Widget build(BuildContext context) {
    if (taxes == null || taxes!.isEmpty) {
      return TextCustom(
        title: "No tax applied".tr,
        fontSize: 11,
        color: isDark ? AppThemeData.grey500 : AppThemeData.grey500,
      );
    }
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: taxes!.map((t) {
        final label = t.isFix == true
            ? "${t.name ?? ''} (${t.value ?? '0'})"
            : "${t.name ?? ''} (${t.value ?? '0'}%)";
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: isDark
                ? AppThemeData.primary500.withOpacity(0.35)
                : AppThemeData.primary50,
            borderRadius: BorderRadius.circular(4),
          ),
          child: TextCustom(
            title: label,
            fontSize: 10,
            color: AppThemeData.primary500,
            fontFamily: FontFamily.medium,
          ),
        );
      }).toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Bottom action bar
// ─────────────────────────────────────────────────────────────────────────

class _BottomActionBar extends StatelessWidget {
  final int count;
  final bool isDark;
  final bool enabled;
  final bool isApplying;
  final VoidCallback onApply;

  const _BottomActionBar({
    required this.count,
    required this.isDark,
    required this.enabled,
    required this.isApplying,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppThemeData.grey1000 : AppThemeData.grey50,
          border: Border(
            top: BorderSide(
                color: isDark ? AppThemeData.grey800 : AppThemeData.grey200),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextCustom(
                title: "$count ${"selected".tr}",
                fontFamily: FontFamily.medium,
                color: isDark ? AppThemeData.grey200 : AppThemeData.grey800,
              ),
            ),
            ElevatedButton.icon(
              onPressed: enabled ? onApply : null,
              icon: isApplying
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.sell_outlined, size: 18),
              label: Text("Apply / Change Tax".tr),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppThemeData.primary300,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                disabledBackgroundColor:
                    isDark ? AppThemeData.grey800 : AppThemeData.grey200,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Apply Tax dialog — FilterChip picker for the admin's product_wise taxes
// ─────────────────────────────────────────────────────────────────────────

class _ApplyTaxDialog extends StatelessWidget {
  final BulkApplyTaxController controller;
  final DarkThemeProvider themeChange;
  const _ApplyTaxDialog({required this.controller, required this.themeChange});

  @override
  Widget build(BuildContext context) {
    // Pre-seed pendingTaxes from the first selected product so this acts like
    // an "edit" when products already share taxes; otherwise start empty.
    // Reset first so reopening the dialog doesn't retain stale state.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.pendingTaxes.isEmpty) {
        final first = controller.products
            .firstWhereOrNull((p) => controller.selectedIds.contains(p.id));
        if (first?.taxes != null)
          controller.pendingTaxes.assignAll(first!.taxes!);
      }
    });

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
                            title: "Apply / Change Tax".tr,
                            fontFamily: FontFamily.bold,
                            fontSize: 16,
                          ),
                          TextCustom(
                            title:
                                "${controller.selectedIds.length} ${"products selected.".tr}",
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
                      color:
                          isDark ? AppThemeData.grey900 : AppThemeData.grey100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextCustom(
                      title:
                          "No product-wise taxes available. Ask admin to add some."
                              .tr,
                      fontSize: 13,
                      color:
                          isDark ? AppThemeData.grey300 : AppThemeData.grey700,
                    ),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: options.map((tax) {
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
                      "Tip: unselect everything to REMOVE tax from the selected products."
                          .tr,
                  fontSize: 11,
                  color: isDark ? AppThemeData.grey500 : AppThemeData.grey600,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: controller.isApplying.value
                          ? null
                          : () {
                              controller.resetPendingTaxes();
                              Navigator.of(context).pop();
                            },
                      child: Text("Cancel".tr),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: controller.isApplying.value
                          ? null
                          : () async {
                              final ok = await controller.applyToSelected();
                              if (ok && Navigator.canPop(context))
                                Navigator.of(context).pop();
                            },
                      icon: controller.isApplying.value
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.check, size: 16),
                      label: Text("Apply".tr),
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
  }
}

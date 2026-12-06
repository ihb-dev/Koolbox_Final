import 'dart:async';
import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:restaurant/app/models/addons_model.dart';
import 'package:restaurant/app/models/product_model.dart';
import 'package:restaurant/app/models/tax_model.dart';
import 'package:restaurant/app/models/variation_model.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant/show_toast_dialogue.dart';
import 'package:restaurant/utils/fire_store_utils.dart';

class ImportAdminProductController extends GetxController {
  final RxList<ProductModel> products = <ProductModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isImporting = false.obs;
  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;

  /// Ids of products the user has ticked. Drives the sticky bottom action bar.
  final RxSet<String> selectedIds = <String>{}.obs;

  /// Admin-defined product-wise taxes pool, loaded when Constant.taxMode
  /// == "product_wise". Presented to the user in a pre-import dialog.
  final RxList<TaxModel> taxOptions = <TaxModel>[].obs;

  /// Taxes the user ticked in the pre-import dialog; applied to every
  /// imported product copy.
  final RxList<TaxModel> pendingTaxes = <TaxModel>[].obs;

  Timer? _debounce;

  @override
  void onInit() {
    load();
    super.onInit();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    searchController.dispose();
    super.onClose();
  }

  Future<void> load() async {
    isLoading.value = true;
    try {
      final data = await FireStoreUtils.getAdminProductList(
          searchQuery: searchQuery.value);
      products.assignAll(data);
      // Load the product-wise tax pool alongside products so the pre-import
      // dialog has them ready. Only needed when the global mode is product.
      try {
        Constant.taxMode = await FireStoreUtils.getTaxMode();
        if (Constant.taxMode == 'product_wise') {
          taxOptions.assignAll(await FireStoreUtils.getProductWiseTaxList());
        } else {
          taxOptions.clear();
        }
      } catch (e, stack) {
        developer.log("Error loading tax mode / product-wise tax pool:",
            error: e, stackTrace: stack);
      }
    } finally {
      isLoading.value = false;
    }
  }

  void togglePendingTax(TaxModel tax) {
    if (pendingTaxes.any((t) => t.id == tax.id)) {
      pendingTaxes.removeWhere((t) => t.id == tax.id);
    } else {
      pendingTaxes.add(tax);
    }
  }

  void resetPendingTaxes() => pendingTaxes.clear();

  void onSearchChanged(String value) {
    searchQuery.value = value;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), load);
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    load();
  }

  bool isSelected(String id) => selectedIds.contains(id);

  void toggleSelected(String id) {
    if (selectedIds.contains(id)) {
      selectedIds.remove(id);
    } else {
      selectedIds.add(id);
    }
  }

  void clearSelection() => selectedIds.clear();

  /// Save every selected admin product through the server-authoritative
  /// product creation callable. The server enforces and decrements quota
  /// atomically for each successful product. Pops with `true` after any save.
  Future<void> importSelected() async {
    if (selectedIds.isEmpty || isImporting.value) return;

    final vendor = Constant.vendorModel;
    if (vendor == null || vendor.id == null || vendor.id!.isEmpty) {
      ShowToastDialog.toast(
          "Please add your restaurant first before importing.".tr);
      return;
    }

    final selected = products
        .where((p) => p.id != null && selectedIds.contains(p.id))
        .toList();
    if (selected.isEmpty) return;

    // Subscription quota gate — matches the single-add flow's semantics.
    final owner = Constant.ownerModel;
    final remainingRaw = owner?.remainingProducts;
    final countsAgainstQuota = Constant.isSubscriptionEnable == true &&
        owner?.subscriptionPlanId != null &&
        owner!.subscriptionPlanId!.isNotEmpty &&
        remainingRaw != null &&
        remainingRaw != '-1';
    if (countsAgainstQuota) {
      final remaining = int.tryParse(remainingRaw) ?? 0;
      if (remaining < selected.length) {
        ShowToastDialog.toast(
          "You can only add $remaining more product(s) on your plan. Unselect some items or upgrade."
              .tr,
        );
        return;
      }
    }

    isImporting.value = true;
    ShowToastDialog.showLoader("Importing ${selected.length} product(s)...".tr);
    int saved = 0;
    try {
      for (final src in selected) {
        final copy = _copyForVendor(src, vendor.id!);
        final ok = await FireStoreUtils.updateProduct(copy);
        if (ok) saved++;
      }

      if (saved > 0 && owner?.id != null) {
        await FireStoreUtils.getOwnerProfile(owner!.id!);
      }

      ShowToastDialog.closeLoader();

      if (saved == selected.length) {
        ShowToastDialog.toast("Imported $saved product(s).".tr);
      } else if (saved > 0) {
        ShowToastDialog.toast(
            "Imported $saved of ${selected.length}. Some failed — please retry."
                .tr);
      } else {
        ShowToastDialog.toast("Import failed. Please try again.".tr);
      }
    } catch (e, stack) {
      ShowToastDialog.closeLoader();
      developer.log("Bulk import failed", error: e, stackTrace: stack);
      ShowToastDialog.toast("Import failed. Please try again.".tr);
    } finally {
      isImporting.value = false;
      if (saved > 0) {
        selectedIds.clear();
        pendingTaxes.clear();
        Get.back(result: true);
      }
    }
  }

  ProductModel _copyForVendor(ProductModel src, String vendorId) {
    return ProductModel(
      id: Constant.getUuid(),
      vendorId: vendorId,
      productName: src.productName,
      categoryId: src.categoryId,
      categoryModel: src.categoryModel,
      subCategoryId: src.subCategoryId,
      subCategoryModel: src.subCategoryModel,
      foodType: src.foodType,
      discountType: src.discountType,
      maxQuantity: src.maxQuantity,
      inStock: src.inStock ?? true,
      price: src.price,
      discount: src.discount,
      description: src.description,
      productImage: src.productImage,
      itemTag: src.itemTag,
      preparationTime: src.preparationTime,
      addonsList: src.addonsList == null
          ? <AddonsModel>[]
          : src.addonsList!
              .map((a) => AddonsModel(
                  name: a.name, price: a.price, inStock: a.inStock ?? true))
              .toList(),
      variationList: src.variationList == null
          ? <VariationModel>[]
          : src.variationList!
              .map((v) => VariationModel(
                    name: v.name,
                    inStock: v.inStock ?? true,
                    optionList: v.optionList == null
                        ? <OptionModel>[]
                        : v.optionList!
                            .map((o) =>
                                OptionModel(name: o.name, price: o.price))
                            .toList(),
                  ))
              .toList(),
      likedUser: const [],
      reviewSum: '0.0',
      reviewCount: '0.0',
      searchKeywords: Constant.generateKeywords(src.productName ?? ''),
      createAt: Timestamp.now(),
      // Apply the taxes the user picked in the pre-import dialog. Only set
      // when we're in product-wise mode and the user actually chose any.
      taxes: (Constant.taxMode == 'product_wise' && pendingTaxes.isNotEmpty)
          ? List<TaxModel>.from(pendingTaxes)
          : null,
    );
  }
}

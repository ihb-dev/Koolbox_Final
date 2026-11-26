// ignore_for_file: non_constant_identifier_names, depend_on_referenced_packages

import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:developer';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:restaurant/utils/image_crop_helper.dart';
import 'package:restaurant/app/models/addons_model.dart';
import 'package:restaurant/app/models/category_model.dart';
import 'package:restaurant/app/models/product_model.dart';
import 'package:restaurant/app/models/sub_category_model.dart';
import 'package:restaurant/app/models/tax_model.dart';
import 'package:restaurant/app/models/variation_model.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant/show_toast_dialogue.dart';
import 'package:restaurant/utils/api_services.dart';
import 'package:restaurant/utils/fire_store_utils.dart';

class AddMenuItemsScreenController extends GetxController {
  GlobalKey<FormState> itemDetailsFormKey = GlobalKey<FormState>();
  GlobalKey<FormState> priceDetailsFormKey = GlobalKey<FormState>();

  RxString isSelected = "".obs;
  Rx<TextEditingController> itemNameController = TextEditingController().obs;
  Rx<TextEditingController> itemDescriptionController = TextEditingController().obs;
  Rx<TextEditingController> preparationTimeController = TextEditingController().obs;
  Rx<TextEditingController> priceController = TextEditingController().obs;
  Rx<TextEditingController> addonsNameController = TextEditingController().obs;
  Rx<TextEditingController> addonsPriceController = TextEditingController().obs;
  Rx<TextEditingController> discountController = TextEditingController().obs;
  Rx<TextEditingController> maxQuantityController = TextEditingController().obs;
  Rx<TextEditingController> variationNameController = TextEditingController().obs;
  RxList<TextEditingController> optionNameController = <TextEditingController>[].obs;
  RxList<TextEditingController> optionPriceController = <TextEditingController>[].obs;
  RxBool itemInStock = true.obs;
  RxBool addonsInStock = true.obs;
  RxBool variationInStock = true.obs;
  Rx<FoodType> foodType = FoodType.veg.obs;
  final ImagePicker imagePicker = ImagePicker();
  Rx<String> itemImage = "".obs;
  Rx<CategoryModel> selectedCategory = CategoryModel().obs;
  RxList<CategoryModel> categoryList = <CategoryModel>[].obs;
  Rx<SubCategoryModel> selectedSubCategory = SubCategoryModel().obs;
  RxList<SubCategoryModel> subCategoryList = <SubCategoryModel>[].obs;
  RxList<SubCategoryModel> subCategoryWithoutCategoryList = <SubCategoryModel>[].obs;
  RxList<AddonsModel> addonsList = <AddonsModel>[].obs;
  RxList<VariationModel> variationList = <VariationModel>[].obs;
  RxList<String> tagsList = <String>[].obs;
  RxString selectedTags = "".obs;
  List<String> discountType = ["Fixed", "Percentage"];
  RxString selectedDiscountType = "".obs;
  RxList<String> pageList = <String>["Add Menu Item", "Add Price Details", "Add Addons Details", "Add Variations Details", "Select Tags"].obs;
  var currentStep = 0.obs;
  RxString productModelId = "".obs;
  Rx<ProductModel> productModel = ProductModel().obs;
  Rx<bool> isLoading = false.obs;
  Rx<bool> generateVariationDataGenerated = false.obs;

  RxList<ProductModel> productList = <ProductModel>[].obs;

  // ── Product-wise tax (shown only when Constant.taxMode == "product_wise") ──
  // Pool of admin-defined taxes the restaurant can attach to a product.
  RxList<TaxModel> productWiseTaxOptions = <TaxModel>[].obs;
  // Tax entries the restaurant has selected for the current product.
  RxList<TaxModel> selectedTaxes = <TaxModel>[].obs;

  @override
  Future<void> onInit() async {
    await getData();
    addOptionController();
    super.onInit();
  }

  RxList<OptionModel> setOptionListFromController() {
    RxList<OptionModel> optionList = <OptionModel>[].obs;
    try {
      for (int i = 0; i < optionNameController.length; i++) {
        optionList.add(
          OptionModel(
            name: optionNameController[i].value.text,
            price: optionPriceController[i].value.text,
          ),
        );
      }
    } catch (e, stack) {
      developer.log("Error setting option list from controller:", error: e, stackTrace: stack);
    }
    return optionList;
  }

  void setOptionControllersFromList(List<OptionModel> optionList) {
    try {
      optionNameController.value = [];
      optionPriceController.value = [];

      for (var option in optionList) {
        optionNameController.add(TextEditingController(text: option.name.toString()));
        optionPriceController.add(TextEditingController(text: option.price.toString()));
      }
    } catch (e, stack) {
      developer.log("Error setting option controllers from list:", error: e, stackTrace: stack);
    }
    update();
  }

  void addOptionController() {
    try {
      optionNameController.add(TextEditingController());
      optionPriceController.add(TextEditingController());
    } catch (e, stack) {
      developer.log("Error adding option controller:", error: e, stackTrace: stack);
    }
    update();
  }

  void removeOptionController() {
    try {
      if (optionNameController.isNotEmpty && optionPriceController.isNotEmpty) {
        optionNameController.removeAt(optionNameController.length - 1);
        optionPriceController.removeAt(optionPriceController.length - 1);
      }
    } catch (e, stack) {
      developer.log("Error removing option controller:", error: e, stackTrace: stack);
    }
    update();
  }

  bool areAllDetailsFilledOfAddMenuItem() {
    try {
      return itemImage.value.isNotEmpty &&
          itemNameController.value.text.isNotEmpty &&
          itemDescriptionController.value.text.isNotEmpty &&
          selectedCategory.value.id != null &&
          selectedSubCategory.value.id != null;
    } catch (e, stack) {
      developer.log("Error All Details Filled:", error: e, stackTrace: stack);
      return false;
    }
  }

  bool areAllDetailsFilledOfPriceDetails() {
    try {
      return selectedDiscountType.value.isNotEmpty &&
          priceController.value.text.isNotEmpty &&
          discountController.value.text.isNotEmpty &&
          maxQuantityController.value.text.isNotEmpty;
    } catch (e, stack) {
      developer.log("Error All Details Filled:", error: e, stackTrace: stack);
      return false;
    }
  }

  bool areAllDetailsFilledOfAddonsDetails() {
    try {
      return addonsNameController.value.text.isNotEmpty && addonsPriceController.value.text.isNotEmpty;
    } catch (e, stack) {
      developer.log("Error All Details Filled:", error: e, stackTrace: stack);
      return false;
    }
  }

  Future<void> getData() async {
    try {
      isLoading.value = true;

      try {
        final categories = await FireStoreUtils.getCategoryList();
        if (categories != null) {
          categoryList.value = categories;
        }
      } catch (e, stack) {
        developer.log("Error fetching category list:", error: e, stackTrace: stack);
      }

      try {
        final subCategories = await FireStoreUtils.getSubCategoryListWithoutCategoryId();
        if (subCategories != null) {
          subCategoryWithoutCategoryList.value = subCategories;
        }
      } catch (e, stack) {
        developer.log("Error fetching category list:", error: e, stackTrace: stack);
      }

      try {
        final tags = await FireStoreUtils.getTagsList();
        if (tags != null) {
          tagsList.value = tags;
        }
      } catch (e, stack) {
        developer.log("Error fetching tags list:", error: e, stackTrace: stack);
      }

      // Load global tax mode and, if product-wise is enabled, the admin's
      // product-wise tax pool so restaurants can multi-select while editing.
      try {
        Constant.taxMode = await FireStoreUtils.getTaxMode();
        if (Constant.taxMode == 'product_wise') {
          productWiseTaxOptions.value = await FireStoreUtils.getProductWiseTaxList();
        } else {
          productWiseTaxOptions.clear();
        }
      } catch (e, stack) {
        developer.log("Error loading tax mode / product-wise tax pool:", error: e, stackTrace: stack);
      }

      getArgument();

      final products = await FireStoreUtils.getProductList(Constant.vendorModel!.id);
      if (products != null) {
        productList.value = products;
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getArgument() async {
    try {
      dynamic argumentData = Get.arguments;
      if (argumentData == null) return;

      if (argumentData['productModelId'] != null) {
        productModelId.value = argumentData['productModelId'];
        try {
          final value = await FireStoreUtils.getProduct(productModelId.toString());
          if (value != null) {
            productModel.value = value;
            await _applyValuesFromSource(value);
          }
        } catch (e, stack) {
          developer.log("Error fetching product data:", error: e, stackTrace: stack);
        }
      }
    } finally {
      update();
    }
  }

  Future<void> _applyValuesFromSource(ProductModel value) async {
    itemNameController.value.text = value.productName ?? '';
    itemDescriptionController.value.text = value.description ?? '';
    priceController.value.text = value.price ?? '';
    discountController.value.text = value.discount ?? '';
    maxQuantityController.value.text = value.maxQuantity ?? '';
    itemInStock.value = value.inStock ?? true;
    foodType.value = value.foodType == "Veg" ? FoodType.veg : FoodType.nonVeg;
    itemImage.value = value.productImage ?? '';

    int index = categoryList.indexWhere((element) => element.id == value.categoryId);
    if (index != -1) {
      selectedCategory.value = categoryList[index];
      await getSubCategory(selectedCategory.value.id.toString());
    }

    int index1 = subCategoryList.indexWhere((element) => element.id == value.subCategoryId);
    if (index1 != -1) {
      selectedSubCategory.value = subCategoryList[index1];
    }

    selectedDiscountType.value = value.discountType ?? '';
    addonsList.value = List.from(value.addonsList ?? []);
    variationList.value = List.from(value.variationList ?? []);
    selectedTags.value = value.itemTag ?? '';
    preparationTimeController.value.text = value.preparationTime ?? '';
    // Restore previously selected product-wise taxes (if any).
    selectedTaxes.value = List<TaxModel>.from(value.taxes ?? []);
  }

  Future<void> getSubCategory(String categoryId) async {
    try {
      final value = await FireStoreUtils.getSubCategoryList(categoryId);
      if (value != null) {
        subCategoryList.value = value;
      }
    } finally {
      update();
    }
  }

  void nextStep() {
    try {
      if (currentStep.value < pageList.length - 1) {
        currentStep.value++;
      }
    } catch (e, stack) {
      developer.log("Error in nextStep:", error: e, stackTrace: stack);
    }
  }

  void previousStep() {
    try {
      if (currentStep.value > 0) {
        currentStep.value--;
      }
    } catch (e, stack) {
      developer.log("Error in previousStep:", error: e, stackTrace: stack);
    }
  }

  Future<String?> pickFile() async {
    try {
      // Pick + crop in one step. Product photos are shown in 1:1 slots in
      // the customer app, so we lock the cropper to a square ratio. The
      // restaurant chooses the framing, then we still run our existing
      // compress pass for storage size.
      final croppedPath = await ImageCropHelper.pickAndCrop(
        source: ImageSource.gallery,
        aspect: ImageCropHelper.square,
        imageQuality: 60,
        compressQuality: 60,
        dialogTitle: 'Crop Product Image'.tr,
      );

      if (croppedPath == null) return null;

      final allowedExtensions = ['jpg', 'jpeg', 'png'];
      final extension = croppedPath.split('.').last.toLowerCase();

      if (!allowedExtensions.contains(extension)) {
        ShowToastDialog.toast("Only JPG, JPEG, and PNG images are allowed".tr);
        return null;
      }

      Uint8List? compressedBytes = await FlutterImageCompress.compressWithFile(
        croppedPath,
        quality: 50,
      );

      if (compressedBytes == null) {
        ShowToastDialog.toast("Image compression failed".tr);
        return null;
      }

      File compressedFile = File(croppedPath);
      await compressedFile.writeAsBytes(compressedBytes);
      return compressedFile.path;
    } on PlatformException catch (e, stack) {
      developer.log("Error picking image:", error: e, stackTrace: stack);
    } catch (e, stack) {
      developer.log("Error picking image:", error: e, stackTrace: stack);
    }
    return null;
  }

  Future<void> saveData() async {
    ShowToastDialog.showLoader("Please Wait..".tr);
    try {
      bool isNewProduct = productModel.value.id == null;
      if (productModel.value.id == null || productModel.value.vendorId == null) {
        productModel.value.id = Constant.getUuid();
        productModel.value.vendorId = Constant.vendorModel!.id;
      }

      productModel.value.productName = itemNameController.value.text;
      productModel.value.categoryId = selectedCategory.value.id;
      productModel.value.categoryModel = selectedCategory.value;
      productModel.value.subCategoryId = selectedSubCategory.value.id;
      productModel.value.subCategoryModel = selectedSubCategory.value;
      productModel.value.searchKeywords = Constant.generateKeywords(itemNameController.value.text);
      if (!Constant.hasValidUrl(itemImage.value)) {
        productModel.value.productImage = await Constant.uploadRestaurantImage(
          itemImage.value,
          productModel.value.id!,
        );
      }

      productModel.value.foodType = Constant.vendorModel!.vendorType == "Veg"
          ? "Veg"
          : Constant.vendorModel!.vendorType == "Non veg"
              ? "Non veg"
              : foodType.value == FoodType.veg
                  ? "Veg"
                  : "Non veg";

      productModel.value.discountType = selectedDiscountType.value;
      productModel.value.discount = discountController.value.text;
      productModel.value.price = priceController.value.text;
      productModel.value.maxQuantity = maxQuantityController.value.text;
      productModel.value.inStock = itemInStock.value;
      productModel.value.description = itemDescriptionController.value.text;
      productModel.value.createAt = Timestamp.now();
      productModel.value.addonsList = addonsList;
      productModel.value.variationList = variationList;
      productModel.value.itemTag = selectedTags.toString();
      productModel.value.preparationTime = preparationTimeController.value.text;
      // Persist product-wise taxes. Only meaningful when admin has enabled
      // product-wise mode; in order-wise mode we write null so the product
      // doc stays clean.
      productModel.value.taxes = (Constant.taxMode == 'product_wise' && selectedTaxes.isNotEmpty)
          ? List<TaxModel>.from(selectedTaxes)
          : null;

      bool isUpdate = await FireStoreUtils.updateProduct(productModel.value);
      if (isUpdate) {
        Get.back(result: true);
        if (isNewProduct) {
          if (Constant.isSubscriptionEnable == true &&
              Constant.ownerModel!.subscriptionPlanId != null &&
              Constant.ownerModel!.subscriptionPlanId!.isNotEmpty &&
              Constant.ownerModel!.remainingProducts != '0' &&
              Constant.ownerModel!.remainingProducts != '-1' &&
              Constant.ownerModel!.remainingProducts != null) {
            int remainingProducts = int.parse(Constant.ownerModel!.remainingProducts!) - 1;

            Constant.ownerModel!.remainingProducts = remainingProducts.toString();
            await FireStoreUtils.updateOwner(Constant.ownerModel!);
          }
        }
      }
    } catch (e, stack) {
      developer.log("Error Saving Date:", error: e, stackTrace: stack);
    } finally {
      ShowToastDialog.closeLoader();
    }
  }

  Future<void> generateNameDescription() async {
    if (itemNameController.value.text.isEmpty) {
      ShowToastDialog.toast("Please enter item name first".tr);
      return;
    }
    try {
      generateVariationDataGenerated.value = true;
      final jsonString = await ApiServices().generateBasicInfo(itemNameController.value.text, categoryList, subCategoryWithoutCategoryList);
      final Map<String, dynamic> decoded = jsonDecode(jsonString);
      log("Generated Product ::::::::::::::::: $decoded");
      itemNameController.value.text = decoded['itemName'];
      itemDescriptionController.value.text = decoded['description'];
      selectedCategory.value = categoryList.firstWhere((element) => element.id == decoded['categoryModel']['id']);
      await getSubCategory(selectedCategory.value.id.toString());
      selectedSubCategory.value = subCategoryList.firstWhere((element) => element.id == decoded['subCategoryModel']['id']);
    } catch (e, stack) {
      developer.log("Error generating product:", error: e, stackTrace: stack);
      ShowToastDialog.toast("Failed to generate product details: $e");
    } finally {
      generateVariationDataGenerated.value = false;
    }
  }

  Future<void> generatePriceDiscount() async {
    try {
      generateVariationDataGenerated.value = true;
      final jsonString = await ApiServices().generatePricing(
        itemNameController.value.text,
        itemDescriptionController.value.text,
      );
      final Map<String, dynamic> decoded = jsonDecode(jsonString);
      final price = decoded['price']?.toString().trim() ?? '0';
      final discount = decoded['discount']?.toString().trim() ?? '0';
      priceController.value.text = price;
      discountController.value.text = discount;
      developer.log("Generated Price: $price, Discount: $discount");
    } catch (e, stack) {
      developer.log("Error generating product:", error: e, stackTrace: stack);
      ShowToastDialog.toast("Failed to generate product details: $e");
    } finally {
      generateVariationDataGenerated.value = false;
    }
  }

  Future<void> generateAddons() async {
    try {
      generateVariationDataGenerated.value = true;

      final jsonString = await ApiServices().generateAddons(itemNameController.value.text);
      final List<dynamic> decoded = jsonDecode(jsonString);
      final generatedAddons = decoded.map((addon) => AddonsModel.fromJson(addon as Map<String, dynamic>)).toList();
      addonsList.value = generatedAddons;
      log("Addons::::::::::::::::::::::${generatedAddons.toString()}");
    } catch (e, stack) {
      developer.log("Error generating Addons:", error: e, stackTrace: stack);
      ShowToastDialog.toast("Failed to generate product details: $e");
    } finally {
      generateVariationDataGenerated.value = false;
    }
  }

  Future<void> generateVariations() async {
    try {
      generateVariationDataGenerated.value = true;
      final jsonString = await ApiServices().generateVariations(itemNameController.value.text);
      final cleaned = jsonString.trim();
      final jsonStart = cleaned.indexOf('[');
      final jsonEnd = cleaned.lastIndexOf(']');
      if (jsonStart == -1 || jsonEnd == -1) {
        throw Exception("Invalid JSON format from AI");
      }
      final validJson = cleaned.substring(jsonStart, jsonEnd + 1);
      final List<dynamic> decoded = jsonDecode(validJson);
      final generateVariation = decoded.map((v) => VariationModel.fromJson(v as Map<String, dynamic>)).toList();
      variationList.value = generateVariation;
      log("variationList::::::::::::::::::::::${generateVariation.toString()}");
    } catch (e, stack) {
      developer.log("Error generating Variation:", error: e, stackTrace: stack);
      ShowToastDialog.toast("Failed to generate product details");
    } finally {
      generateVariationDataGenerated.value = false;
    }
  }
}

enum FoodType { veg, nonVeg }

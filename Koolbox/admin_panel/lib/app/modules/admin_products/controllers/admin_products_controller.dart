import 'dart:convert';
import 'dart:developer';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/addons_model.dart';
import 'package:admin_panel/app/models/category_model.dart';
import 'package:admin_panel/app/models/product_model.dart';
import 'package:admin_panel/app/models/sub_category_model.dart';
import 'package:admin_panel/app/models/variation_model.dart';
import 'package:admin_panel/app/utils/api_services.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:image_picker/image_picker.dart';
import '../../../constant/collection_name.dart';
import '../utils/excel_import_utils.dart';

class AdminProductsController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();
  RxString title = "Admin Foods".tr.obs;
  RxBool isLoading = true.obs;
  RxBool isEditing = false.obs;

  RxInt selectedGender = 1.obs;
  RxBool isSearchEnable = true.obs;

  var currentPage = 1.obs;
  var startIndex = 1.obs;
  var endIndex = 1.obs;
  var totalPage = 1.obs;
  RxList<ProductModel> currentPageUser = <ProductModel>[].obs;
  Rx<TextEditingController> dateFiledController = TextEditingController().obs;
  Rx<TextEditingController> searchController = TextEditingController().obs;
  Rx<TextEditingController> itemNameController = TextEditingController().obs;
  Rx<TextEditingController> itemDescriptionController = TextEditingController().obs;
  Rx<TextEditingController> itemPriceController = TextEditingController().obs;
  Rx<TextEditingController> foodPreparationController = TextEditingController().obs;
  Rx<TextEditingController> maxQtyController = TextEditingController().obs;
  Rx<TextEditingController> discountController = TextEditingController().obs;
  Rx<TextEditingController> addonsNameController = TextEditingController().obs;
  Rx<TextEditingController> variationsOptionNameController = TextEditingController().obs;
  Rx<TextEditingController> addonsPriceController = TextEditingController().obs;
  Rx<TextEditingController> variationsPriceController = TextEditingController().obs;
  List<String> discountType = ["Fixed", "Percentage"];
  RxString selectedDiscountType = "".obs;
  List<String> itemType = ["Veg", "Non veg", "Both"];
  RxString selectedItemType = "Veg".obs;
  Rx<CategoryModel> selectedCategory = CategoryModel().obs;
  RxList<CategoryModel> categoryList = <CategoryModel>[].obs;
  Rx<SubCategoryModel> selectedSubCategory = SubCategoryModel().obs;
  RxList<SubCategoryModel> subCategoryWithoutCategoryList = <SubCategoryModel>[].obs;
  RxList<SubCategoryModel> subCategoryList = <SubCategoryModel>[].obs;
  RxList<AddonsModel> addonsList = <AddonsModel>[].obs;

  RxList<VariationModel> variationList = <VariationModel>[].obs;

  Rx<TextEditingController> variationNameController = TextEditingController().obs;
  Rx<TextEditingController> optionNameController = TextEditingController().obs;
  Rx<TextEditingController> optionPriceController = TextEditingController().obs;

  RxBool itemInStock = true.obs;
  RxBool variationInStockDemo = true.obs;
  RxBool addonsInStock = true.obs;
  var independentSwitchState = true.obs;
  RxBool addonsVariationsInStock = true.obs;
  RxBool variationInStock = true.obs;
  RxBool isActive = true.obs;
  RxList<String> tagsList = <String>[].obs;
  RxString selectedTags = "".obs;
  RxString editingId = ''.obs;
  Rx<ProductModel> productModel = ProductModel().obs;
  Rx<File> imageFile = File('').obs;
  RxString imageURL = "".obs;
  Rx<TextEditingController> imageController = TextEditingController().obs;
  RxString mimeType = 'image/png'.obs;
  Rx<bool> generateVariationDataGenerated = false.obs;

  @override
  void onInit() {
    getData();
    super.onInit();
  }

  Future<void> getData() async {
    totalItemPerPage.value = Constant.numOfPageIemList.first;
    await getFood();
    isLoading.value = false;
    update();
  }

  Future<void> removeProduct(ProductModel productModel) async {
    Constant.waitingLoader();
    try {
      await FirebaseFirestore.instance.collection(CollectionName.adminProduct).doc(productModel.id).delete().then((value) {
        Get.back();
        ShowToastDialog.successToast("Product deleted.".tr);
        getFood();
      }).catchError((error) {
        ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
      });
    } catch (e) {
      Get.back();
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    }
  }

  void toggleIndependentSwitch(bool value) {
    independentSwitchState.value = value;
  }

  void addVariation(String name, bool inStock) {
    variationList.add(
      VariationModel(name: name, inStock: inStock, optionList: []),
    );
    variationNameController.value.clear();
  }

  void addOptionToVariation(int variationIndex, String optionName, String optionPrice) {
    String validatedOptionName = optionName.isEmpty ? "N/A" : optionName;
    String validatedOptionPrice = optionPrice.isEmpty ? "N/A" : optionPrice;

    OptionModel option = OptionModel(name: validatedOptionName, price: validatedOptionPrice);
    variationList[variationIndex].optionList?.add(option);
    variationList.refresh();

    optionNameController.value.clear();
    optionPriceController.value.clear();
  }

  void removeOptionToVariation(int variationIndex) {
    variationList.removeAt(variationIndex);
    variationList.refresh();
  }

  void removeOptionFromVariation(int variationIndex, int optionIndex) {
    variationList[variationIndex].optionList?.removeAt(optionIndex);
    variationList.refresh();
  }

  Future<void> getFood() async {
    await FireStoreUtils.countAdminProducts();
    await setPagination(totalItemPerPage.value);

    await FireStoreUtils.getCategory().then(
      (value) {
        categoryList.value = value;
      },
    );

    await FireStoreUtils.getSubCategoryListWithoutCategoryId().then(
      (value) {
        subCategoryWithoutCategoryList.value = value!;
      },
    );
    await FireStoreUtils.getItemTags().then(
      (value) {
        tagsList.value = value;
      },
    );

    update();
  }

  void removeVariation(int index) {
    variationList.removeAt(index);
    variationList.refresh();
  }

  Rx<DateTimeRange> selectedDate = DateTimeRange(
          start: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 0, 0, 0),
          end: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 23, 59, 0))
      .obs;

  Future<void> setPagination(String page) async {
    totalItemPerPage.value = page;
    int itemPerPage = pageValue(page);
    totalPage.value = (Constant.adminProductLength! / itemPerPage).ceil();
    startIndex.value = (currentPage.value - 1) * itemPerPage;
    endIndex.value = (currentPage.value * itemPerPage) > Constant.adminProductLength! ? Constant.adminProductLength! : (currentPage.value * itemPerPage);
    if (endIndex.value < startIndex.value) {
      currentPage.value = 1;
      setPagination(page);
    } else {
      try {
        List<ProductModel> currentPageUserData = await FireStoreUtils.getAllAdminProduct(currentPage.value, itemPerPage, searchController.value.text);
        currentPageUser.value = currentPageUserData;
      } catch (error) {
        log(error.toString());
      }
    }
    update();
  }

  RxString totalItemPerPage = '0'.obs;

  int pageValue(String data) {
    if (data == 'All') {
      return Constant.adminProductLength!;
    } else {
      return int.parse(data);
    }
  }

  Future<void> getSubCategory(String categoryId) async {
    await FireStoreUtils.getSubCategoryList(categoryId).then(
      (value) {
        if (value != null) {
          subCategoryList.value = value;
        }
      },
    );
    update();
  }

  Future<void> saveItem() async {
    String docId = Constant.getUuid();
    Constant.waitingLoader();

    if (productModel.value.id == null || productModel.value.vendorId == null) {
      productModel.value.id = docId;
    }

    productModel.value.productName = itemNameController.value.text;
    productModel.value.categoryId = selectedCategory.value.id;
    productModel.value.categoryModel = selectedCategory.value;
    productModel.value.subCategoryId = selectedSubCategory.value.id;
    productModel.value.subCategoryModel = selectedSubCategory.value;
    productModel.value.variationList = variationList;

    if (imageURL.isEmpty || imageURL.value == '') {
      imageURL.value = await FireStoreUtils.uploadPic(
        PickedFile(imageFile.value.path),
        "admin_product/${FireStoreUtils.getCurrentUid()}",
        docId,
        mimeType.value,
      );
      productModel.value.productImage = imageURL.value;
    } else {
      productModel.value.productImage = imageURL.value;
    }

    productModel.value.foodType = selectedItemType.value;
    productModel.value.discountType = selectedDiscountType.value;
    productModel.value.discount = discountController.value.text;
    productModel.value.price = itemPriceController.value.text;
    productModel.value.preparationTime = foodPreparationController.value.text;
    productModel.value.maxQuantity = maxQtyController.value.text;
    productModel.value.inStock = itemInStock.value;
    productModel.value.description = itemDescriptionController.value.text;
    productModel.value.createAt = Timestamp.now();
    productModel.value.addonsList = addonsList;
    productModel.value.itemTag = selectedTags.toString();
    productModel.value.searchKeywords = Constant.generateKeywords(itemNameController.value.text);
    await FireStoreUtils.addAdminProduct(productModel.value);
    Get.back();
    Get.back();
    setDefaultData();
    getFood();
  }

  Future<void> getArguments(ProductModel productsModel) async {
    productModel.value = productsModel;
    isEditing.value = true;
    editingId.value = productModel.value.id!;
    imageFile.value = File('');
    imageURL.value = productModel.value.productImage!;
    imageController.value.text = productModel.value.productImage!;
    itemNameController.value.text = productModel.value.productName!;
    itemDescriptionController.value.text = productModel.value.description!;
    itemPriceController.value.text = productModel.value.price!;
    foodPreparationController.value.text = productModel.value.preparationTime!;
    maxQtyController.value.text = productModel.value.maxQuantity!;
    discountController.value.text = productModel.value.discount!;
    selectedDiscountType.value = productModel.value.discountType!;
    variationList.value = productModel.value.variationList!;
    int index = categoryList.indexWhere((element) => element.id == productModel.value.categoryId);
    if (index != -1) {
      selectedCategory.value = categoryList[index];
      await getSubCategory(selectedCategory.value.id.toString());
    }
    int index1 = subCategoryList.indexWhere((element) => element.id == productModel.value.subCategoryId);
    if (index1 != -1) {
      selectedSubCategory.value = subCategoryList[index1];
    }
    selectedItemType.value = productModel.value.foodType!;
    itemInStock.value = productModel.value.inStock!;
    selectedTags.value = productModel.value.itemTag!;
    addonsList.value = productModel.value.addonsList!;
  }

  Future<void> updateProduct() async {
    Constant.waitingLoader();
    try {
      String docId = productModel.value.id!;
      if (imageFile.value.path.isNotEmpty) {
        String url = await FireStoreUtils.uploadPic(PickedFile(imageFile.value.path), "admin_product", docId, mimeType.value);
        productModel.value.productImage = url;
      } else {
        productModel.value.productImage = imageURL.toString();
      }

      productModel.value.productName = itemNameController.value.text;
      productModel.value.categoryId = selectedCategory.value.id;
      productModel.value.categoryModel = selectedCategory.value;
      productModel.value.subCategoryId = selectedSubCategory.value.id;
      productModel.value.subCategoryModel = selectedSubCategory.value;
      productModel.value.variationList = variationList;
      productModel.value.foodType = selectedItemType.value;
      productModel.value.discountType = selectedDiscountType.value;
      productModel.value.discount = discountController.value.text;
      productModel.value.price = itemPriceController.value.text;
      productModel.value.preparationTime = foodPreparationController.value.text;
      productModel.value.maxQuantity = maxQtyController.value.text;
      productModel.value.inStock = itemInStock.value;
      productModel.value.description = itemDescriptionController.value.text;
      productModel.value.addonsList = addonsList;
      productModel.value.itemTag = selectedTags.toString();
      productModel.value.searchKeywords = Constant.generateKeywords(itemNameController.value.text);

      await FireStoreUtils.updateAdminProduct(productModel.value);
      await FireStoreUtils.countAdminProducts();
      setPagination(totalItemPerPage.value);
      Get.back();
      Get.back();
    } catch (e) {
      Get.back();
      ShowToastDialog.errorToast("Update failed. Please try again.");
    }
  }

  void setDefaultData() {
    productModel.value = ProductModel();
    imageURL.value = "";
    itemNameController.value.text = "";
    itemPriceController.value.text = "";
    foodPreparationController.value.text = "";
    itemDescriptionController.value.text = "";
    discountController.value.text = "";
    maxQtyController.value.text = "";
    selectedTags.value = "";
    selectedItemType.value = "Veg";
    variationList.clear();
    variationNameController.value.clear();
    optionNameController.value.clear();
    optionPriceController.value.clear();
    selectedCategory.value = CategoryModel();
    selectedSubCategory.value = SubCategoryModel();
    selectedDiscountType.value = "";
    imageFile.value = File('');
    mimeType.value = 'image/png';
    addonsList.value = [];
    itemInStock.value = true;
    isActive.value = true;
    isEditing.value = false;
  }

  RxBool isImporting = false.obs;

  void downloadDemoExcel() {
    try {
      ExcelImportUtils.downloadDemoExcel();
      ShowToastDialog.successToast("Template downloaded.".tr);
    } catch (e) {
      ShowToastDialog.errorToast("Failed to download template.".tr);
    }
  }

  /// Returns a list of errors to surface to the admin.
  /// Empty list = full success; non-empty = either column/format/validation issues
  /// or partial save failures. The caller should show them in a dialog.
  Future<List<String>> pickAndImportExcel() async {
    if (isImporting.value) return const [];
    try {
      // file_picker 11.x removed the `platform` instance; static methods now
      // live directly on the FilePicker class.
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return const [];
      final picked = result.files.first;
      if (picked.bytes == null) {
        ShowToastDialog.errorToast("Could not read the selected file.".tr);
        return const [];
      }

      isImporting.value = true;
      Constant.waitingLoader();

      final parsed = ExcelImportUtils.parseProductExcel(
        bytes: picked.bytes!,
        categories: categoryList,
        subCategories: subCategoryWithoutCategoryList,
        tags: tagsList,
      );

      if (parsed.errors.isNotEmpty) {
        Get.back();
        isImporting.value = false;
        return parsed.errors;
      }

      if (parsed.products.isEmpty) {
        Get.back();
        isImporting.value = false;
        ShowToastDialog.errorToast("No valid product rows found in the file.".tr);
        return const [];
      }

      final fireStore = FirebaseFirestore.instance;
      int saved = 0;
      final saveErrors = <String>[];
      for (var i = 0; i < parsed.products.length; i++) {
        final p = parsed.products[i];
        try {
          await fireStore.collection(CollectionName.adminProduct).doc(p.id).set(p.toJson());
          saved++;
        } catch (e) {
          saveErrors.add('Row ${i + 2}: failed to save "${p.productName}" — ${e.toString()}');
        }
      }

      await FireStoreUtils.countAdminProducts();
      await setPagination(totalItemPerPage.value);
      Get.back();
      isImporting.value = false;

      ShowToastDialog.successToast("Imported $saved product(s).".tr);
      return saveErrors;
    } catch (e) {
      if (Get.isDialogOpen == true) Get.back();
      isImporting.value = false;
      ShowToastDialog.errorToast("Import failed. Please try again.".tr);
      return const [];
    }
  }

  Future<void> generateFullProduct() async {
    if (itemNameController.value.text.isEmpty) {
      ShowToastDialog.errorToast("Please enter item name".tr);
      return;
    }
    try {
      generateVariationDataGenerated.value = true;
      final jsonString = await ApiServices().generateFullProductData(
        itemNameController.value.text,
        categoryList,
        subCategoryWithoutCategoryList,
      );
      final Map<String, dynamic> decoded = jsonDecode(jsonString);
      log("Generated Full Product ::::::::::::::::: $decoded");
      itemNameController.value.text = decoded['itemName'];
      itemDescriptionController.value.text = decoded['description'];
      selectedCategory.value = categoryList.firstWhere(
        (element) => element.id == decoded['categoryModel']['id'],
      );
      await getSubCategory(selectedCategory.value.id.toString());
      selectedSubCategory.value = subCategoryList.firstWhere(
        (element) => element.id == decoded['subCategoryModel']['id'],
      );
      itemPriceController.value.text = decoded['price']?.toString().trim() ?? '0';
      discountController.value.text = decoded['discount']?.toString().trim() ?? '0';
      final addons = (decoded['addons'] as List<dynamic>).map((e) => AddonsModel.fromJson(e as Map<String, dynamic>)).toList();
      addonsList.value = addons;
      final variations = (decoded['variations'] as List<dynamic>).map((v) => VariationModel.fromJson(v as Map<String, dynamic>)).toList();
      variationList.value = variations;
      ShowToastDialog.successToast("Product details generated successfully!".tr);
    } catch (e, stack) {
      developer.log("Error generating full product:", error: e, stackTrace: stack);
      ShowToastDialog.errorToast("Failed to generate product details.");
    } finally {
      generateVariationDataGenerated.value = false;
    }
  }
}

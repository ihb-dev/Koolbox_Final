// ignore_for_file: depend_on_referenced_packages

import 'dart:io';

import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/category_model.dart';
import 'package:admin_panel/app/models/sub_category_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SubCategoryController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();
  RxString title = "Sub Categories".tr.obs;
  Rx<TextEditingController> categoryName = TextEditingController().obs;
  Rx<TextEditingController> categoryImageName = TextEditingController().obs;
  Rx<File> imageFile = File('').obs;
  RxString mimeType = 'image/png'.obs;
  RxBool isLoading = true.obs;
  RxList<SubCategoryModel> subCategoryList = <SubCategoryModel>[].obs;
  RxBool isEditing = false.obs;
  RxBool isActive = false.obs;
  RxBool isImageUpdated = false.obs;
  RxString imageURL = "".obs;
  RxString editingId = "".obs;
  RxString categoryImage = "".obs;
  Rx<SubCategoryModel> subCategoryModel = SubCategoryModel().obs;
  RxList<CategoryModel> categoryList = <CategoryModel>[].obs;
  Rx<CategoryModel> selectedCategory = CategoryModel().obs;

  Rx<TextEditingController> categoryNameController = TextEditingController().obs;

  var currentPage = 1.obs;
  var startIndex = 1.obs;
  var endIndex = 1.obs;
  var totalPage = 1.obs;
  RxString totalItemPerPage = '0'.obs;
  RxList<SubCategoryModel> currentPageSubCategory = <SubCategoryModel>[].obs;

  // ────────────────────── KPI / overview state ─────────────────────────
  //
  // The big optimization here is `_categoryNameById` — we used to fire
  // one Firestore read PER row (FutureBuilder calling
  // getCategoryByCategoryID inside DataCell), so a 50-row page meant 50
  // round trips just to render the parent name. We now fetch all
  // categories once in `getData()`, build a map, and the table reads
  // names with `categoryNameFor(id)` — zero per-row I/O.

  /// Category id → category name lookup, populated once per `getData`.
  final RxMap<String, String> _categoryNameById = <String, String>{}.obs;

  /// Number of distinct parent categories that have at least one
  /// sub-category under them.
  final RxInt categoriesInUse = 0.obs;

  /// Categories without any sub-categories (helps spot gaps in the
  /// catalogue at a glance).
  final RxInt categoriesWithoutSubs = 0.obs;

  @override
  void onInit() {
    getConstantData();
    super.onInit();
  }

  Future<void> getConstantData() async {
    totalItemPerPage.value = Constant.numOfPageIemList.first;
    await getData();
    isLoading.value = false;
  }

  /// Fetches sub-categories AND the parent category list in parallel
  /// (they're independent collections), then builds the lookup map and
  /// the KPI numbers in a single pass.
  Future<void> getData() async {
    final results = await Future.wait([
      FireStoreUtils.getSubCategory(),
      FireStoreUtils.getCategory(),
    ]);

    subCategoryList.value = results[0] as List<SubCategoryModel>;
    categoryList.value = results[1] as List<CategoryModel>;

    // Build the id→name lookup once; the table reads from this map
    // instead of firing a per-row FutureBuilder.
    final Map<String, String> nameById = {};
    for (final c in categoryList) {
      if (c.id != null) {
        nameById[c.id!] = c.categoryName ?? "";
      }
    }
    _categoryNameById.value = nameById;

    // KPI numbers — derive from the collections we already have in
    // memory, no extra reads.
    final Set<String> usedParentIds = {};
    for (final s in subCategoryList) {
      if (s.categoryId != null && s.categoryId!.isNotEmpty) {
        usedParentIds.add(s.categoryId!);
      }
    }
    categoriesInUse.value = usedParentIds.length;
    categoriesWithoutSubs.value =
        categoryList.where((c) => c.id != null && !usedParentIds.contains(c.id)).length;

    await setSubCategoriesPagination(totalItemPerPage.value);
  }

  /// Cached lookup used by the table's "Category" column.
  /// Returns "Category not assigned" when the parent is missing /
  /// pointing at a deleted record.
  String categoryNameFor(String? categoryId) {
    if (categoryId == null || categoryId.isEmpty) {
      return "Category not assigned".tr;
    }
    final name = _categoryNameById[categoryId];
    if (name == null || name.trim().isEmpty) {
      return "Category not assigned".tr;
    }
    return name;
  }

  void setDefaultData() {
    categoryNameController.value.clear();
    subCategoryModel.value = SubCategoryModel();
    selectedCategory.value = CategoryModel();
    isEditing.value = false;
  }

  Future<void> getArguments(SubCategoryModel categoryModel) async {
    categoryNameController.value.text = categoryModel.subCategoryName!;
    subCategoryModel.value.id = categoryModel.id;
    selectedCategory.value = categoryList.firstWhere(
      (subCategory) => subCategory.id == categoryModel.categoryId,
      orElse: () => CategoryModel(), // Default value if not found
    );
  }

  Future<void> saveSubCategory() async {
    try {
      Constant.waitingLoader();
      subCategoryModel.value.categoryId = selectedCategory.value.id;
      subCategoryModel.value.subCategoryName = categoryNameController.value.text;
      if (isEditing.value != true) {
        subCategoryModel.value.id = Constant.getUuid();
      }

      await FireStoreUtils.addSubCategory(subCategoryModel.value);
      Get.back();
      getData();
    } catch (e) {
      Get.back();
      ShowToastDialog.errorToast("Something went wrong".tr);
    }
  }

  Future<void> removeCategory(SubCategoryModel categoryModel) async {
    try {
      Constant.waitingLoader();
      await FirebaseFirestore.instance.collection(CollectionName.subCategory).doc(categoryModel.id).delete();
      Get.back();
      ShowToastDialog.successToast("Sub Category deleted.".tr);
      getData();
    } catch (error) {
      Get.back();
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    }
  }

  int pageSubCategoryValue(String data) {
    if (data == 'All') {
      return subCategoryList.length;
    } else {
      return int.parse(data);
    }
  }

  Future<void> setSubCategoriesPagination(String page) async {
    totalItemPerPage.value = page;

    int itemPerPage = pageSubCategoryValue(page);

    totalPage.value = (subCategoryList.length / itemPerPage).ceil();

    startIndex.value = (currentPage.value - 1) * itemPerPage;

    endIndex.value = (currentPage.value * itemPerPage) > subCategoryList.length ? subCategoryList.length : (currentPage.value * itemPerPage);

    if (endIndex.value < startIndex.value) {
      currentPage.value = 1;
      setSubCategoriesPagination(page);
    } else {
      currentPageSubCategory.value = subCategoryList.sublist(startIndex.value, endIndex.value);
    }
  }
}

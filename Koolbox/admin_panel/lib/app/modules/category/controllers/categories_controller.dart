// ignore_for_file: depend_on_referenced_packages

import 'dart:io';

import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/category_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CategoryController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();
  RxString title = "Categories".tr.obs;
  Rx<TextEditingController> categoryNameController = TextEditingController().obs;
  Rx<TextEditingController> categoryImageName = TextEditingController().obs;
  Rx<File> imageFile = File('').obs;
  RxString mimeType = 'image/png'.obs;
  RxBool isLoading = true.obs;
  RxList<CategoryModel> categoryList = <CategoryModel>[].obs;
  Rx<CategoryModel> categoryModel = CategoryModel().obs;
  RxBool isEditing = false.obs;
  RxBool isActive = false.obs;
  RxBool isImageUpdated = false.obs;
  RxString imageURL = "".obs;
  RxString editingId = "".obs;
  RxString categoryImage = "".obs;

  var currentPage = 1.obs;
  var startIndex = 1.obs;
  var endIndex = 1.obs;
  var totalPage = 1.obs;
  RxString totalItemPerPage = '0'.obs;
  RxList<CategoryModel> currentPageCategory = <CategoryModel>[].obs;
  final RxMap<String, int> subCategoryCountByCategory = <String, int>{}.obs;

  final RxInt totalSubCategories = 0.obs;

  final RxInt activeCategoryCount = 0.obs;

  @override
  void onInit() {
    getDataConstant();
    super.onInit();
  }

  Future<void> getDataConstant() async {
    totalItemPerPage.value = Constant.numOfPageIemList.first;
    await getData();
    isLoading.value = false;
  }

  void setDefaultData() {
    categoryNameController.value.text = "";
    categoryImageName.value.text = "";
    imageURL.value = '';
    imageFile.value = File('');
    mimeType.value = 'image/png';
    isActive.value = false;
    isEditing.value = false;
    isImageUpdated.value = false;
    editingId.value = "";
  }

  /// Fetches categories + builds the KPI / sub-category counts in one pass.
  ///
  /// We deliberately run the two reads in parallel rather than chaining
  /// them — they're independent collections and the page is meaningless
  /// until both arrive.
  Future<void> getData() async {
    final results = await Future.wait([
      FireStoreUtils.getCategory(),
      FirebaseFirestore.instance.collection(CollectionName.subCategory).get(),
    ]);

    final List<CategoryModel> data = results[0] as List<CategoryModel>;
    final QuerySnapshot subSnap = results[1] as QuerySnapshot;

    categoryList.value = data;
    activeCategoryCount.value = data.where((c) => c.active == true).length;

    // Aggregate sub-category counts per parent category id. One pass
    // over the snapshot — O(N) and stays in memory for the table to use
    // without firing an extra query per row.
    final Map<String, int> counts = {};
    for (final doc in subSnap.docs) {
      final raw = doc.data();
      if (raw is Map) {
        final parent = raw['categoryId']?.toString();
        if (parent != null && parent.isNotEmpty) {
          counts[parent] = (counts[parent] ?? 0) + 1;
        }
      }
    }
    subCategoryCountByCategory.value = counts;
    totalSubCategories.value = subSnap.docs.length;

    await setCategoriesPagination(totalItemPerPage.value);
  }

  /// Convenience accessor for the per-row sub-category count column.
  int subCategoryCountFor(String? categoryId) => categoryId == null ? 0 : (subCategoryCountByCategory[categoryId] ?? 0);

  Future<void> removeCategory(CategoryModel categoryModel) async {
    Constant.waitingLoader();
    try {
      final subCategoriesQuery = await FirebaseFirestore.instance.collection(CollectionName.subCategory).where('categoryId', isEqualTo: categoryModel.id).get();
      for (var doc in subCategoriesQuery.docs) {
        await FirebaseFirestore.instance.collection(CollectionName.subCategory).doc(doc.id).delete();
      }
      await FirebaseFirestore.instance.collection(CollectionName.category).doc(categoryModel.id).delete();
      ShowToastDialog.successToast("Category and its subcategories deleted.".tr);
      getData();
    } catch (error) {
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    } finally {
      Get.back();
    }
  }

  void setEditData(CategoryModel model) {
    isEditing.value = true;
    editingId.value = model.id ?? "";
    categoryNameController.value.text = model.categoryName ?? "";
    imageURL.value = model.image ?? "";
    isActive.value = model.active ?? false;
    imageFile.value = File('');
    categoryImageName.value.text = "";
    isImageUpdated.value = false;
  }

  int pageCategoryValue(String data) {
    if (data == 'All') {
      return categoryList.length;
    } else {
      return int.parse(data);
    }
  }

  Future<void> setCategoriesPagination(String page) async {
    totalItemPerPage.value = page;

    int itemPerPage = pageCategoryValue(page);

    totalPage.value = (categoryList.length / itemPerPage).ceil();

    startIndex.value = (currentPage.value - 1) * itemPerPage;

    endIndex.value = (currentPage.value * itemPerPage) > categoryList.length ? categoryList.length : (currentPage.value * itemPerPage);

    if (endIndex.value < startIndex.value) {
      currentPage.value = 1;
      setCategoriesPagination(page);
    } else {
      currentPageCategory.value = categoryList.sublist(startIndex.value, endIndex.value);
    }
  }
}

import 'dart:io';

import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/cuisine_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class CuisineController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();
  RxString title = "Cuisine".tr.obs;
  RxBool isLoading = true.obs;
  RxBool isEditing = false.obs;
  RxBool isActive = false.obs;

  RxList<CuisineModel> cuisineList = <CuisineModel>[].obs;
  Rx<CuisineModel> cuisineModel = CuisineModel().obs;

  Rx<TextEditingController> cuisineNameController = TextEditingController().obs;
  Rx<TextEditingController> cuisineImageName = TextEditingController().obs;
  Rx<File> cuisineFile = File('').obs;
  RxString mimeType = 'image/png'.obs;
  RxBool isImageUpdated = false.obs;
  RxString cuisineURL = "".obs;

  var currentPage = 1.obs;
  var startIndex = 1.obs;
  var endIndex = 1.obs;
  var totalPage = 1.obs;
  RxString totalItemPerPage = '0'.obs;
  RxList<CuisineModel> currentPageCuisine = <CuisineModel>[].obs;

  @override
  void onInit() {
    getData();
    super.onInit();
  }

  Future<void> getData() async {
    totalItemPerPage.value = Constant.numOfPageIemList.first;
    List<CuisineModel>? data = await FireStoreUtils.getAllCuisine();
    cuisineList.value = data;
    await setCuisinePagination(totalItemPerPage.value);
    isLoading.value = false;
  }

  void setDefaultData() {
    cuisineNameController.value.text = "";
    isActive.value = false;
    cuisineImageName.value.clear();
    cuisineURL.value = '';
    cuisineFile.value = File('');
    mimeType.value = 'image/png';
    isImageUpdated.value = false;
    isEditing.value = false;
  }

  void setEditData(CuisineModel model) {
    isEditing.value = true;
    cuisineModel.value = model;
    cuisineNameController.value.text = model.cuisineName ?? "";
    isActive.value = model.active ?? false;
    cuisineURL.value = model.image ?? "";
    cuisineFile.value = File('');
    cuisineImageName.value.clear();
    isImageUpdated.value = false;
  }

  Future<void> addCuisine() async {
    try {
      Constant.waitingLoader();
      cuisineModel.value.id = Constant.getRandomString(20);
      cuisineModel.value.cuisineName = cuisineNameController.value.text;
      cuisineModel.value.active = isActive.value;

      if (cuisineFile.value.path.isNotEmpty && cuisineFile.value.path != "") {
        String url = await FireStoreUtils.uploadPic(PickedFile(cuisineFile.value.path), "cuisineImage", cuisineModel.value.id.toString(), mimeType.value);
        cuisineModel.value.image = url;
      }
      await FireStoreUtils.addCuisine(cuisineModel.value);
      await getData();
      Get.back();
      Get.back();
    } catch (e) {
      Get.back();
      ShowToastDialog.errorToast("Something went wrong".tr);
    }
  }

  Future<void> updateCuisine() async {
    try {
      Constant.waitingLoader();
      cuisineModel.value.cuisineName = cuisineNameController.value.text;
      cuisineModel.value.active = isActive.value;
      if (cuisineFile.value.path.isNotEmpty) {
        String? downloadUrl = await FireStoreUtils.uploadPic(PickedFile(cuisineFile.value.path), "cuisineImage", cuisineModel.value.id.toString(), mimeType.value);
        cuisineModel.value.image = downloadUrl;
      }
      await FireStoreUtils.updateCuisine(cuisineModel.value);
      await getData();
      Get.back();
      Get.back();
    } catch (e) {
      Get.back();
      ShowToastDialog.errorToast("Something went wrong".tr);
    }
  }

  Future<void> removeCuisine(CuisineModel cuisineModel) async {
    try {
      Constant.waitingLoader();
      await FireStoreUtils.fireStore.collection(CollectionName.cuisine).doc(cuisineModel.id).delete();
      Get.back();
      ShowToastDialog.successToast("Cuisine removed.".tr);
      getData();
    } catch (error) {
      Get.back();
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    }
  }

  int pageCuisineValue(String data) {
    if (data == 'All') {
      return cuisineList.length;
    } else {
      return int.parse(data);
    }
  }

  Future<void> setCuisinePagination(String page) async {
    totalItemPerPage.value = page;

    int itemPerPage = pageCuisineValue(page);

    totalPage.value = (cuisineList.length / itemPerPage).ceil();

    startIndex.value = (currentPage.value - 1) * itemPerPage;

    endIndex.value = (currentPage.value * itemPerPage) > cuisineList.length ? cuisineList.length : (currentPage.value * itemPerPage);

    if (endIndex.value < startIndex.value) {
      currentPage.value = 1;
      setCuisinePagination(page);
    } else {
      currentPageCuisine.value = cuisineList.sublist(startIndex.value, endIndex.value);
    }
  }
}

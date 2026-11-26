// ignore_for_file: depend_on_referenced_packages

import 'dart:io';

import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/banner_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class BannerScreenController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();
  RxString title = "Banner".tr.obs;
  Rx<TextEditingController> bannerImageName = TextEditingController().obs;
  Rx<File> imageFile = File('').obs;
  RxString mimeType = 'image/png'.obs;
  RxBool isLoading = true.obs;
  RxList<BannerModel> bannerList = <BannerModel>[].obs;
  Rx<BannerModel> bannerModel = BannerModel().obs;

  RxBool isEditing = false.obs;
  RxBool isImageUpdated = false.obs;
  RxString imageURL = "".obs;
  RxString editingId = "".obs;

  // Banner Pagination
  var currentPage = 1.obs;
  var startIndex = 1.obs;
  var endIndex = 1.obs;
  var totalPage = 1.obs;
  RxString totalItemPerPage = '0'.obs;
  RxList<BannerModel> currentPageBanners = <BannerModel>[].obs;

  @override
  void onInit() {
    getData();
    super.onInit();
  }

  Future<void> getData() async {
    totalItemPerPage.value = Constant.numOfPageIemList.first;
    List<BannerModel> data = await FireStoreUtils.getBanner();
    bannerList.value = data;
    await setBannerPagination(totalItemPerPage.value);
    isLoading.value = false;
  }

  void setDefaultData() {
    bannerImageName.value.text = "";
    isEditing.value = false;
    bannerImageName.value.clear();
    imageFile.value = File('');
    mimeType.value = 'image/png';
    editingId.value = '';
    isEditing.value = false;
    isImageUpdated.value = false;
    imageURL.value = '';
  }

  Future<void> updateBanner(BuildContext context) async {
    Constant.waitingLoader();
    try {
      String docId = bannerModel.value.id!;
      if (imageFile.value.path.isNotEmpty) {
        String url = await FireStoreUtils.uploadPic(PickedFile(imageFile.value.path), "bannerImage", docId, mimeType.value);
        bannerModel.value.image = url;
      } else {
        bannerModel.value.image = imageURL.value;
      }
      await FireStoreUtils.updateBanner(bannerModel.value);
      int index = bannerList.indexWhere((e) => e.id == docId);
      if (index != -1) {
        bannerList[index] = bannerModel.value;
        bannerList.refresh();
      }
      setDefaultData();
      Navigator.pop(Get.context!);
      ShowToastDialog.successToast("Banner updated successfully".tr);
    } catch (e) {
      Navigator.pop(Get.context!);
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    }
  }

  Future<void> addBanner(BuildContext context) async {
    if (imageFile.value.path.isEmpty) {
      ShowToastDialog.errorToast("Please select a valid banner image".tr);
      return;
    }
    Constant.waitingLoader();
    try {
      String docId = Constant.getRandomString(20);
      String url = await FireStoreUtils.uploadPic(PickedFile(imageFile.value.path), "bannerImage", docId, mimeType.value);
      BannerModel newBanner = BannerModel(id: docId, image: url, isEnable: true);
      await FireStoreUtils.addBanner(newBanner);
      bannerList.insert(0, newBanner);
      bannerList.refresh();
      setDefaultData();
      Navigator.pop(Get.context!);
      ShowToastDialog.successToast("Banner added successfully...!".tr);
    } catch (e) {
      Navigator.pop(Get.context!);
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    }
  }

  Future<void> removeBanner(BannerModel bannerModel) async {
    Constant.waitingLoader();
    try {
      await FirebaseFirestore.instance.collection(CollectionName.banner).doc(bannerModel.id).delete();
      bannerList.removeWhere((e) => e.id == bannerModel.id);
      bannerList.refresh();
      Navigator.pop(Get.context!);
      ShowToastDialog.successToast("Banner deleted...!".tr);
    } catch (e) {
      Navigator.pop(Get.context!);
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    }
  }

  int pageBannerValue(String data) {
    if (data == 'All') {
      return bannerList.length;
    } else {
      return int.parse(data);
    }
  }

  Future<void> setBannerPagination(String page) async {
    totalItemPerPage.value = page;
    int itemPerPage = pageBannerValue(page);
    totalPage.value = (bannerList.length / itemPerPage).ceil();
    startIndex.value = (currentPage.value - 1) * itemPerPage;
    endIndex.value = (currentPage.value * itemPerPage) > bannerList.length ? bannerList.length : (currentPage.value * itemPerPage);
    if (endIndex.value < startIndex.value) {
      currentPage.value = 1;
      setBannerPagination(page);
    } else {
      currentPageBanners.value = bannerList.sublist(startIndex.value, endIndex.value);
    }
  }
}

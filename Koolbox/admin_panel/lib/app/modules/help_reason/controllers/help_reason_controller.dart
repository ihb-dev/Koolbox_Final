import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/help_support_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HelpReasonController extends GetxController {
  RxString title = "Help & Support Reason".tr.obs;
  RxBool isLoading = true.obs;
  RxBool isEditing = false.obs;
  RxInt editingIndex = 0.obs;
  RxBool isImageUpload = false.obs;
  RxList<HelpReasonModel> helpReasonList = <HelpReasonModel>[].obs;
  Rx<TextEditingController> titleController = TextEditingController().obs;
  Rx<TextEditingController> descriptionController = TextEditingController().obs;
  List<String> userType = ["Customer", "Driver", "Vendor"];
  RxString selectedUserType = "Customer".obs;

  var currentPage = 1.obs;
  var startIndex = 1.obs;
  var endIndex = 1.obs;
  var totalPage = 1.obs;
  RxString totalItemPerPage = '0'.obs;
  RxList<HelpReasonModel> currentPageHelp = <HelpReasonModel>[].obs;

  @override
  void onInit() {
    getData();
    super.onInit();
  }

  Future<void> getData() async {
    totalItemPerPage.value = Constant.numOfPageIemList.first;
    helpReasonList.value = await FireStoreUtils.getHelpReason();
    await setHelpPagination(totalItemPerPage.value);
    isLoading.value = false;
  }

  void setDefaultData() {
    titleController.value.clear();
    descriptionController.value.clear();
    isEditing.value = false;
    selectedUserType.value = "Customer";
    editingIndex.value = -1;
    isImageUpload.value = false;
  }

  Future<void> addReason() async {
    Constant.waitingLoader();
    try {
      helpReasonList.add(HelpReasonModel(
        title: titleController.value.text,
        description: descriptionController.value.text,
        allowImageUpload: isImageUpload.value,
        type: selectedUserType.value.toLowerCase(),
      ));
      await FireStoreUtils.addHelpReason(helpReasonList);
      ShowToastDialog.successToast("Help reason Added.".tr);
      setDefaultData();
      getData();
      Get.back();
    } catch (e) {
      ShowToastDialog.errorToast("Something went wrong".tr);
    } finally {
      ShowToastDialog.closeLoader();
    }
  }

  void setEditData(HelpReasonModel model, int index) {
    isEditing.value = true;
    editingIndex.value = index;
    titleController.value.text = model.title ?? "";
    descriptionController.value.text = model.description ?? "";
    selectedUserType.value = model.type == "customer"
        ? "Customer"
        : model.type == "driver"
            ? "Driver"
            : "Vendor";
    isImageUpload.value = model.allowImageUpload ?? false;
  }

  Future<void> updateReason() async {
    Constant.waitingLoader();
    try {
      helpReasonList[editingIndex.value] = HelpReasonModel(
        title: titleController.value.text,
        description: descriptionController.value.text,
        allowImageUpload: isImageUpload.value,
        type: selectedUserType.value.toLowerCase(),
      );
      bool isUpdate = await FireStoreUtils.addHelpReason(helpReasonList);
      if (isUpdate) {
        Get.back();
        ShowToastDialog.successToast("Help reason Update.".tr);
        setDefaultData();
        getData();
      }
    } catch (e) {
      ShowToastDialog.errorToast("Something went wrong".tr);
    } finally {
      ShowToastDialog.closeLoader();
    }
  }

  Future<void> removeReason(int index) async {
    Constant.waitingLoader();
    try {
      helpReasonList.removeAt(index);
      await FireStoreUtils.addHelpReason(helpReasonList);
      ShowToastDialog.successToast("Help reason deleted.".tr);
      setDefaultData();
      getData();
      Get.back();
    } catch (e) {
      ShowToastDialog.errorToast("Something went wrong".tr);
    } finally {
      ShowToastDialog.closeLoader();
    }
  }

  int pageHelpValue(String data) {
    if (data == 'All') {
      return helpReasonList.length;
    } else {
      return int.parse(data);
    }
  }

  Future<void> setHelpPagination(String page) async {
    totalItemPerPage.value = page;
    int itemPerPage = pageHelpValue(page);
    totalPage.value = (helpReasonList.length / itemPerPage).ceil();
    startIndex.value = (currentPage.value - 1) * itemPerPage;
    endIndex.value = (currentPage.value * itemPerPage) > helpReasonList.length ? helpReasonList.length : (currentPage.value * itemPerPage);
    if (endIndex.value < startIndex.value) {
      currentPage.value = 1;
      setHelpPagination(page);
    } else {
      currentPageHelp.value = helpReasonList.sublist(startIndex.value, endIndex.value);
    }
  }
}

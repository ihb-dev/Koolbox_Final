// ignore_for_file: depend_on_referenced_packages

import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CancellingReasonController extends GetxController {
  RxString title = "Cancelling Reason".tr.obs;
  RxBool isLoading = true.obs;
  RxBool isEditing = false.obs;
  RxString editingValue = "".obs;

  RxList<String> cancellingReasonList = <String>[].obs;
  Rx<TextEditingController> reasonController = TextEditingController().obs;

  @override
  void onInit() {
    getData();
    super.onInit();
  }

  Future<void> getData() async {
    cancellingReasonList.value = await FireStoreUtils.getCancellingReason();
    isLoading.value = false;
  }

  void setDefaultData() {
    reasonController.value.text = "";
    editingValue.value = "";
    isEditing.value = false;
    isLoading.value = false;
  }

  Future<void> addReason() async {
    Constant.waitingLoader();
    try {
      cancellingReasonList.add(reasonController.value.text);
      await FireStoreUtils.addCancellingReason(cancellingReasonList);
      setDefaultData();
      Get.back();
    } catch (e) {
      ShowToastDialog.errorToast("Something went wrong".tr);
    } finally {
      ShowToastDialog.closeLoader();
    }
  }

  Future<void> updateReason() async {
    Constant.waitingLoader();
    try {
      cancellingReasonList[cancellingReasonList.indexWhere((element) => element == editingValue.value)] = reasonController.value.text;
      await FireStoreUtils.addCancellingReason(cancellingReasonList);
      setDefaultData();
      Get.back();
    } catch (e) {
      ShowToastDialog.errorToast("Update Failed".tr);
    } finally {
      ShowToastDialog.closeLoader();
    }
  }

  Future<void> removeReason(String reason) async {
    Constant.waitingLoader();
    try {
      cancellingReasonList.remove(reason);
      await FirebaseFirestore.instance.collection(CollectionName.settings).doc("cancelling_reason").set({"reasons": cancellingReasonList});
      Get.back();
      ShowToastDialog.successToast("Reason Deleted Successfully".tr);
    } catch (e) {
      ShowToastDialog.errorToast("Delete Failed".tr);
    } finally {
      ShowToastDialog.closeLoader();
    }
  }
}

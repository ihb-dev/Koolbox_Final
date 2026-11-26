// ignore_for_file: depend_on_referenced_packages

import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DriverCancellingReasonController extends GetxController {
  RxString title = "Driver Cancelling Reason".tr.obs;
  RxBool isLoading = true.obs;
  RxBool isEditing = false.obs;
  RxString editingValue = "".obs;

  RxList<String> driverCancellingReasonList = <String>[].obs;
  Rx<TextEditingController> reasonController = TextEditingController().obs;

  @override
  void onInit() {
    getData();
    super.onInit();
  }

  Future<void> getData() async {
    driverCancellingReasonList.value = await FireStoreUtils.getDriverCancellingReason();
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
      driverCancellingReasonList.add(reasonController.value.text);
      await FireStoreUtils.addDriverCancellingReason(driverCancellingReasonList);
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
      isEditing.value = true;
      driverCancellingReasonList[driverCancellingReasonList.indexWhere((element) => element == editingValue.value)] = reasonController.value.text;
      await FireStoreUtils.addDriverCancellingReason(driverCancellingReasonList);
      setDefaultData();
      isEditing.value = false;
      Get.back();
    } catch (e) {
      ShowToastDialog.errorToast("Something went wrong".tr);
    } finally {
      ShowToastDialog.closeLoader();
    }
  }

  Future<void> removeReason(String reason) async {
    driverCancellingReasonList.remove(reason);
    await FirebaseFirestore.instance
        .collection(CollectionName.settings)
        .doc("driver_reject_reason")
        .set(<String, List<String>>{"reasons": driverCancellingReasonList}).then((value) {
      ShowToastDialog.successToast("Driver Cancelling Reason Deleted...!".tr);
    }).catchError((error) {
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    });
    setDefaultData();
  }
}

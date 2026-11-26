// ignore_for_file: depend_on_referenced_packages

import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/send_notification.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/push_notification_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;

class AddNotificationController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();
  RxString title = "Push Notifications".tr.obs;
  RxBool isLoading = true.obs;

  var currentPage = 1.obs;
  var startIndex = 1.obs;
  var endIndex = 1.obs;
  var totalPage = 1.obs;
  RxString totalItemPerPage = '0'.obs;
  RxList<PushNotificationModel> currentPageNotifications = <PushNotificationModel>[].obs;

  Rx<PushNotificationModel> notificationModel = PushNotificationModel().obs;
  RxList<PushNotificationModel> notificationScreenList = <PushNotificationModel>[].obs;
  Rx<TextEditingController> titleController = TextEditingController().obs;
  Rx<TextEditingController> descriptionController = TextEditingController().obs;
  List<String> userType = ["Customer", "Driver", "Vendor"];
  RxString selectedUserType = "Customer".obs;

  @override
  void onInit() {
    totalItemPerPage.value = Constant.numOfPageIemList.first;
    getData();
    super.onInit();
  }

  Future<void> getData() async {
    List<PushNotificationModel> data = await FireStoreUtils.getNotificationScreen();
    notificationScreenList.value = data;
    await setNotificationPagination(totalItemPerPage.value);
    isLoading.value = false;
  }

  void setDefaultData() {
    titleController.value.text = "";
    descriptionController.value.text = "";
    selectedUserType.value = "Customer";
  }

  Future<void> addNotificationScreen() async {
    Constant.waitingLoader();
    try {
      notificationModel.value.id = Constant.getRandomString(20);
      notificationModel.value.title = titleController.value.text;
      notificationModel.value.description = descriptionController.value.text;
      notificationModel.value.type = selectedUserType.value == "Customer"
          ? "customer"
          : selectedUserType.value == "Driver"
              ? "driver"
              : "vendor";
      notificationModel.value.createdAt = Timestamp.now();

      bool result = await FireStoreUtils.addNotificationScreen(notificationModel.value);

      if (result) {
        Get.back();
        Get.back();
        getData();
        ShowToastDialog.successToast("Notification Send Successfully.".tr);
        await SendNotification.sendTopicNotification(
          topic: selectedUserType.value == "Customer"
              ? "go4food-customer"
              : selectedUserType.value == "Driver"
                  ? "go4food-driver"
                  : "go4food-restaurant",
          title: titleController.value.text,
          body: descriptionController.value.text,
        );

        setDefaultData();
      }
    } catch (e) {
      Get.back();
      ShowToastDialog.errorToast("Failed to send notification.".tr);
    }
  }

  Future<void> resendNotification(PushNotificationModel notification) async {
    Constant.waitingLoader();
    try {
      await SendNotification.sendTopicNotification(
        topic: notification.type == "customer"
            ? "go4food-customer"
            : notification.type == "driver"
                ? "go4food-driver"
                : "go4food-restaurant",
        title: notification.title ?? "",
        body: notification.description ?? "",
      );

      ShowToastDialog.successToast("Notification Resent Successfully.".tr);
    } catch (e) {
      ShowToastDialog.errorToast("Failed to resend notification.".tr);
    } finally {
      Get.back();
    }
  }

  Future<void> removeNotification(PushNotificationModel notificationModel) async {
    Constant.waitingLoader();
    try {
      await FirebaseFirestore.instance.collection(CollectionName.notificationFromAdmin).doc(notificationModel.id).delete();
      ShowToastDialog.successToast("Notification deleted...!".tr);
      getData();
    } catch (e) {
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    } finally {
      Get.back();
    }
  }

  int pageNotificationValue(String data) {
    if (data == 'All') {
      return notificationScreenList.length;
    } else {
      return int.parse(data);
    }
  }

  Future<void> setNotificationPagination(String page) async {
    totalItemPerPage.value = page;
    int itemPerPage = pageNotificationValue(page);
    totalPage.value = (notificationScreenList.length / itemPerPage).ceil();
    startIndex.value = (currentPage.value - 1) * itemPerPage;
    endIndex.value = (currentPage.value * itemPerPage) > notificationScreenList.length ? notificationScreenList.length : (currentPage.value * itemPerPage);
    if (endIndex.value < startIndex.value) {
      currentPage.value = 1;
      setNotificationPagination(page);
    } else {
      currentPageNotifications.value = notificationScreenList.sublist(startIndex.value, endIndex.value);
    }
  }
}

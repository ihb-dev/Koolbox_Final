// ignore_for_file: depend_on_referenced_packages

import 'dart:developer';

import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/send_notification.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/driver_user_model.dart';
import 'package:admin_panel/app/models/verify_driver_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class VerifyDeliveryBoyController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();
  RxString title = "Verify Delivery Boy".tr.obs;
  RxBool isLoading = true.obs;
  RxBool isLoadingVehicleDetails = false.obs;
  RxList<DriverUserModel> driverList = <DriverUserModel>[].obs;
  RxList<VerifyDocumentModel> verifyDocumentList = <VerifyDocumentModel>[].obs;
  Rx<DriverUserModel> driverUserDetails = DriverUserModel().obs;

  var currentPage = 1.obs;
  var startIndex = 1.obs;
  var endIndex = 1.obs;
  var totalPage = 1.obs;
  RxList<DriverUserModel> currentPageVerifyDriver = <DriverUserModel>[].obs;
  Rx<TextEditingController> dateFiledController = TextEditingController().obs;
  RxBool isVerify = false.obs;
  RxString editingVerifyDocumentId = "".obs;

  @override
  void onInit() {
    getData();
    super.onInit();
  }

  Future<void> getData() async {
    totalItemPerPage.value = Constant.numOfPageIemList.first;

    dateFiledController.value.text = "${DateFormat('yyyy-MM-dd').format(selectedDate.value.start)} to ${DateFormat('yyyy-MM-dd').format(selectedDate.value.end)}";

    await FireStoreUtils.countUnverifiedDrivers();
    await setPagination(totalItemPerPage.value);
    isLoading.value = false;
  }

  void getArgument(DriverUserModel driverModel) {
    driverUserDetails.value = driverModel;
    editingVerifyDocumentId.value = driverUserDetails.value.driverId!;
    if (driverModel.verifyDocument != null) {
      verifyDocumentList.assignAll(driverModel.verifyDocument!);
    } else {
      verifyDocumentList.clear();
    }
  }

  Rx<DateTimeRange> selectedDateRangeInVerify = (DateTimeRange(
    start: DateTime(DateTime.now().year, DateTime.now().month - 5, 1),
    end: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 23, 59, 59, 999),
  )).obs;

  Future<void> setPagination(String page) async {
    totalItemPerPage.value = page;
    int itemPerPage = pageValue(page);
    totalPage.value = (Constant.unVerifiedDriver! / itemPerPage).ceil();
    startIndex.value = (currentPage.value - 1) * itemPerPage;
    endIndex.value = (currentPage.value * itemPerPage) > Constant.unVerifiedDriver! ? Constant.unVerifiedDriver! : (currentPage.value * itemPerPage);
    if (endIndex.value < startIndex.value) {
      currentPage.value = 1;
      setPagination(page);
    } else {
      try {
        List<DriverUserModel> currentPageDriverData = await FireStoreUtils.getUnverifiedDriver(currentPage.value, itemPerPage);
        currentPageVerifyDriver.value = currentPageDriverData;
      } catch (error) {
        log(error.toString());
      }
    }
    update();
  }

  Rx<DateTimeRange> selectedDate = DateTimeRange(
          start: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 0, 0, 0),
          end: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 23, 59, 0))
      .obs;

  RxString totalItemPerPage = '0'.obs;

  int pageValue(String data) {
    if (data == 'All') {
      return driverList.length;
    } else {
      return int.parse(data);
    }
  }

  Future<void> saveData() async {
    int trueCount = 0;

    // 1. Process Documents and Send Rejection Notifications
    for (var element in verifyDocumentList) {
      // Note: element is already updated in the UI via the Switch
      if (element.isVerify == false) {
        // Send notification for rejected document
        await SendNotification.sendOneNotification(
          isSaveNotification: true,
          token: driverUserDetails.value.fcmToken.toString(),
          title: "Document Rejected",
          body: "Your document has been rejected.",
          payload: {
            "documentId": element.documentId,
            "orderId": element.documentId,
            'driverId': driverUserDetails.value.driverId.toString(),
            'senderId': FireStoreUtils.getCurrentUid(),
            'type': 'document',
            'userType': Constant.driver
          },
        );
      } else {
        trueCount++;
      }
    }

    // 2. Update the main Driver Model
    driverUserDetails.update((val) {
      if (val == null) return;

      // Update the document list in the main model with the new statuses
      val.verifyDocument = List<VerifyDocumentModel>.from(verifyDocumentList);

      // Main Logic: All docs must be verified AND vehicle must be verified
      bool allDocsVerified = (trueCount == verifyDocumentList.length);
      bool vehicleVerified = (val.driverVehicleDetails?.isVerified == true);

      if (allDocsVerified && vehicleVerified) {
        val.isVerified = true;
      } else {
        val.isVerified = false;
      }
    });

    // 3. Save to Firestore
    await FireStoreUtils.updateDriver(driverUserDetails.value);

    // 4. Send Approval Notification if fully verified
    if (driverUserDetails.value.isVerified == true) {
      await SendNotification.sendOneNotification(
        isSaveNotification: true,
        token: driverUserDetails.value.fcmToken.toString(),
        title: "Documents Approved",
        body: "All your documents have been approved and verified.",
        payload: {
          "orderId": "",
          'driverId': driverUserDetails.value.driverId.toString(),
          'senderId': FireStoreUtils.getCurrentUid(),
          'type': 'document',
          'userType': Constant.driver
        },
      );
    }
    ShowToastDialog.successToast("Status Update".tr);

    getData();
  }
}

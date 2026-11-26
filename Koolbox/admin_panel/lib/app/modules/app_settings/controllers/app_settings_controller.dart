// ignore_for_file: deprecated_member_use

import 'dart:developer';

import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/admin_commission_model.dart';
import 'package:admin_panel/app/models/constant_model.dart';
import 'package:admin_panel/app/models/global_value_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppSettingsController extends GetxController {
  Rx<TextEditingController> referralAmountController = TextEditingController().obs;
  Rx<TextEditingController> mapRadiusController = TextEditingController().obs;

  Rx<TextEditingController> minimumDepositController = TextEditingController().obs;
  Rx<TextEditingController> minimumWithdrawalController = TextEditingController().obs;
  Rx<TextEditingController> minimumAmountForOrderAcceptController = TextEditingController().obs;
  Rx<TextEditingController> driverPerKmChargeController = TextEditingController().obs;
  Rx<TextEditingController> secondsForOrderCancelController = TextEditingController().obs;

  Rx<AdminCommission> adminCommissionModel = AdminCommission().obs;
  Rx<ConstantModel> constantModel = ConstantModel().obs;
  Rx<GlobalValueModel> globalValueModel = GlobalValueModel().obs;

  Rx<Status> isGstActive = Status.active.obs;
  List<String> distanceType = ["Km", "Miles"];
  RxString selectedDistanceType = "Km".obs;

  RxString title = "App Settings".tr.obs;
  RxString countryCode = "+91".obs;

  RxBool isLoading = false.obs;

  @override
  void onInit() {
    isLoading.value = true;
    getData();
    isLoading.value = false;
    super.onInit();
  }

  Future<void> getData() async {
    await getSettingData();
    await getGlobalValueSetting();
  }

  Future<void> getSettingData() async {
    await FireStoreUtils.getGeneralSetting().then((value) {
      if (value != null) {
        constantModel.value = value;
        minimumDepositController.value.text = constantModel.value.minimumAmountDeposit!;
        minimumWithdrawalController.value.text = constantModel.value.minimumAmountWithdraw!;
        minimumAmountForOrderAcceptController.value.text = constantModel.value.minimumAmountToOrderAccept ?? "0";
        secondsForOrderCancelController.value.text = constantModel.value.secondsForOrderCancel!;
        referralAmountController.value.text = constantModel.value.referralAmount!;
        countryCode.value = constantModel.value.countryCode!;
      }
    });
  }

  Future<void> getGlobalValueSetting() async {
    await FireStoreUtils.getGlobalValueSetting().then((value) {
      if (value != null) {
        globalValueModel.value = value;
        log("________ ${value.toJson()}");
        selectedDistanceType.value = globalValueModel.value.distanceType!;
      }
    });
  }

  dynamic saveSettingData() async {
    if (minimumDepositController.value.text.trim().isEmpty || minimumDepositController.value.text.trim() == "") {
      return ShowToastDialog.errorToast(" Please Add Deposit".tr);
    } else if (minimumWithdrawalController.value.text.trim().isEmpty || minimumWithdrawalController.value.text.trim() == "") {
      return ShowToastDialog.errorToast(" Please Add Withdrawal Amount".tr);
    } else if (minimumAmountForOrderAcceptController.value.text.trim().isEmpty || minimumAmountForOrderAcceptController.value.text.trim() == "") {
      return ShowToastDialog.errorToast(" Please Add Minimum Amount to Order Accept.".tr);
    } else if (secondsForOrderCancelController.value.text.trim().isEmpty || secondsForOrderCancelController.value.text.trim() == "") {
      return ShowToastDialog.errorToast(" Please Add Seconds for ride Cancellation  ".tr);
    } else if (referralAmountController.value.text.trim().isEmpty || referralAmountController.value.text.trim() == "") {
      return ShowToastDialog.errorToast(" Please Add referral Amount.".tr);
    }
    Constant.waitingLoader();
    try {
      constantModel.value.referralAmount = referralAmountController.value.text;
      constantModel.value.minimumAmountWithdraw = minimumWithdrawalController.value.text;
      constantModel.value.minimumAmountDeposit = minimumDepositController.value.text;
      constantModel.value.minimumAmountToOrderAccept = minimumAmountForOrderAcceptController.value.text;
      constantModel.value.secondsForOrderCancel = secondsForOrderCancelController.value.text;
      constantModel.value.countryCode = countryCode.value;

      globalValueModel.value.distanceType = selectedDistanceType.value;

      await FireStoreUtils.setGeneralSetting(constantModel.value);
      await FireStoreUtils.setGlobalValueSetting(globalValueModel.value);

      ShowToastDialog.successToast("Information saved successfully.".tr);
      Get.back();
    } catch (e) {
      ShowToastDialog.errorToast("Something went wrong: $e");
    } finally {
      ShowToastDialog.closeLoader();
    }
  }
}

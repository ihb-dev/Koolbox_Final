import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/reward_setting_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RewardSettingController extends GetxController {
  RxBool isLoading = false.obs;

  RxString title = "Reward Settings".tr.obs;

  Rx<TextEditingController> pointsPerOrderController = TextEditingController().obs;
  Rx<TextEditingController> conversionRateController = TextEditingController().obs;
  Rx<TextEditingController> minRedemptionController = TextEditingController().obs;
  Rx<TextEditingController> minOrderAmountController = TextEditingController().obs;

  Rx<Status> isActive = Status.active.obs;
  Rx<RewardSettingModel> rewardSettingModel = RewardSettingModel().obs;

  @override
  void onInit() {
    pointsPerOrderController.value.text = "0";
    conversionRateController.value.text = "0";
    minRedemptionController.value.text = "0";
    minOrderAmountController.value.text = "0";
    isLoading.value = true;
    getData();
    isLoading.value = false;
    super.onInit();
  }

  Future<void> getData() async {
    await FireStoreUtils.getRewardSetting().then((value) {
      if (value != null) {
        rewardSettingModel.value = value;
        pointsPerOrderController.value.text = rewardSettingModel.value.pointsPerOrder ?? "0";
        conversionRateController.value.text = rewardSettingModel.value.conversionRate ?? "0";
        minRedemptionController.value.text = rewardSettingModel.value.minRedemptionPoints ?? "0";
        minOrderAmountController.value.text = rewardSettingModel.value.minOrderAmount ?? "0";
        isActive.value = rewardSettingModel.value.isActive == true ? Status.active : Status.inactive;
      }
    });
  }

  Future<void> saveData() async {
    if (pointsPerOrderController.value.text.trim().isEmpty) {
      ShowToastDialog.errorToast("Please enter Points Per Order.".tr);
      return;
    }
    if (conversionRateController.value.text.trim().isEmpty) {
      ShowToastDialog.errorToast("Please enter Conversion Rate.".tr);
      return;
    }
    if (double.tryParse(conversionRateController.value.text.trim()) == null ||
        double.parse(conversionRateController.value.text.trim()) <= 0) {
      ShowToastDialog.errorToast("Conversion Rate must be greater than 0.".tr);
      return;
    }

    try {
      Constant.waitingLoader();
      rewardSettingModel.value.pointsPerOrder = pointsPerOrderController.value.text.trim();
      rewardSettingModel.value.conversionRate = conversionRateController.value.text.trim();
      rewardSettingModel.value.minRedemptionPoints = minRedemptionController.value.text.trim();
      rewardSettingModel.value.minOrderAmount = minOrderAmountController.value.text.trim();
      rewardSettingModel.value.isActive = isActive.value == Status.active;
      await FireStoreUtils.setRewardSetting(rewardSettingModel.value);
      ShowToastDialog.successToast("Information Saved".tr);
    } catch (e) {
      ShowToastDialog.errorToast("Something went wrong".tr);
    } finally {
      Get.back();
    }
  }
}

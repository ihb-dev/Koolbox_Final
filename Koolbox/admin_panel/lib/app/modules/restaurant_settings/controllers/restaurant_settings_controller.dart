import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/constant_model.dart';
import 'package:admin_panel/app/models/global_value_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RestaurantSettingsController extends GetxController {
  RxBool isLoading = true.obs;
  RxString title = "Restaurant Settings".tr.obs;

  Rx<Status> isSubscriptionActive = Status.active.obs;
  Rx<Status> isVendorActive = Status.active.obs;
  Rx<Status> isSelfDeliveryActive = Status.active.obs;

  Rx<TextEditingController> restaurantGlobalRadiusController = TextEditingController().obs;

  Rx<ConstantModel> constantModel = ConstantModel().obs;
  Rx<GlobalValueModel> globalValueModel = GlobalValueModel().obs;

  @override
  void onInit() {
    getData();

    super.onInit();
  }

  Future<void> getData() async {
    await getSettingData();
    await getGlobalValueSetting();
    isLoading.value = false;
  }

  Future<void> getSettingData() async {
    await FireStoreUtils.getGeneralSetting().then((value) {
      if (value != null) {
        constantModel.value = value;
        isSubscriptionActive.value = constantModel.value.isSubscriptionEnable == true ? Status.active : Status.inactive;
        isVendorActive.value = constantModel.value.isVendorDocumentVerification == true ? Status.active : Status.inactive;
        isSelfDeliveryActive.value = constantModel.value.isSelfDelivery == true ? Status.active : Status.inactive;
      }
    });
  }

  Future<void> getGlobalValueSetting() async {
    await FireStoreUtils.getGlobalValueSetting().then((value) {
      if (value != null) {
        globalValueModel.value = value;
        restaurantGlobalRadiusController.value.text = globalValueModel.value.restaurantRadius!;
      }
    });
  }

  dynamic saveSettingData() async {
    if (restaurantGlobalRadiusController.value.text.isEmpty || restaurantGlobalRadiusController.value.text.trim() == "") {
      return ShowToastDialog.errorToast("Please Restaurant Location Radius".tr);
    }
    Constant.waitingLoader();
    try {
      constantModel.value.isSubscriptionEnable = isSubscriptionActive.value == Status.inactive ? false : true;
      constantModel.value.isVendorDocumentVerification = isVendorActive.value == Status.inactive ? false : true;
      constantModel.value.isSelfDelivery = isSelfDeliveryActive.value == Status.inactive ? false : true;

      globalValueModel.value.restaurantRadius = restaurantGlobalRadiusController.value.text;

      await FireStoreUtils.setGeneralSetting(constantModel.value);
      await FireStoreUtils.setGlobalValueSetting(globalValueModel.value);

      if (isSelfDeliveryActive.value == Status.inactive) {
        await FireStoreUtils.disableSelfDeliveryInSubscriptions();
      }

      ShowToastDialog.successToast("Information saved successfully.".tr);
      Get.back();
    } catch (e) {
      ShowToastDialog.errorToast("Something went wrong: $e");
    } finally {
      ShowToastDialog.closeLoader();
    }
  }
}

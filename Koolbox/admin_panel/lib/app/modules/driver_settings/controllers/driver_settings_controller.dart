import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/driver_delivery_charge_model.dart';
import 'package:admin_panel/app/models/global_value_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../models/constant_model.dart' show ConstantModel;

class DriverSettingsController extends GetxController {
  RxBool isLoading = true.obs;
  RxString title = "Driver Settings".tr.obs;

  Rx<TextEditingController> farePerKmController = TextEditingController().obs;
  Rx<TextEditingController> minimumChargeWithinKmController = TextEditingController().obs;
  Rx<TextEditingController> fareMinimumChargeController = TextEditingController().obs;
  Rx<TextEditingController> globalRadiusController = TextEditingController().obs;
  Rx<TextEditingController> globalDriverLocationUpdateController = TextEditingController().obs;

  Rx<Status> isDeliveryChargeActive = Status.active.obs;
  Rx<Status> isDriverActive = Status.active.obs;

  Rx<GlobalValueModel> globalValueModel = GlobalValueModel().obs;
  Rx<ConstantModel> constantModel = ConstantModel().obs;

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
        isDeliveryChargeActive.value = constantModel.value.isDeliveryCharge == true ? Status.active : Status.inactive;
        isDriverActive.value = constantModel.value.isDriverDocumentVerification == true ? Status.active : Status.inactive;
      }
    });
  }

  Future<void> getGlobalValueSetting() async {
    await FireStoreUtils.getGlobalValueSetting().then((value) {
      if (value != null) {
        globalValueModel.value = value;
        farePerKmController.value.text = globalValueModel.value.deliveryCharge!.farPerKm!;
        minimumChargeWithinKmController.value.text = globalValueModel.value.deliveryCharge!.minimumChargeWithinKm!;
        fareMinimumChargeController.value.text = globalValueModel.value.deliveryCharge!.fareMinimumCharge!;
        globalRadiusController.value.text = globalValueModel.value.radius!;
        globalDriverLocationUpdateController.value.text = globalValueModel.value.driverLocationUpdate!;
      }
    });
  }

  dynamic saveSettingData() async {
    if (farePerKmController.value.text.trim().isEmpty || farePerKmController.value.text.trim() == "") {
      return ShowToastDialog.errorToast(" Please Add Fare Per Km".tr);
    } else if (minimumChargeWithinKmController.value.text.trim().isEmpty || minimumChargeWithinKmController.value.text.trim() == "") {
      return ShowToastDialog.errorToast(" Please Add MinimumWithin Km".tr);
    } else if (fareMinimumChargeController.value.text.trim().isEmpty || fareMinimumChargeController.value.text.trim() == "") {
      return ShowToastDialog.errorToast(" Please Add Fare MinimumCharge".tr);
    } else if (globalRadiusController.value.text.trim().isEmpty || globalRadiusController.value.text.trim() == "") {
      return ShowToastDialog.errorToast(" Please Add Global Radius".tr);
    } else if (globalDriverLocationUpdateController.value.text.trim().isEmpty || globalDriverLocationUpdateController.value.text.trim() == "") {
      return ShowToastDialog.errorToast(" Please Add Global Radius".tr);
    }
    Constant.waitingLoader();
    try {
      constantModel.value.isDeliveryCharge = isDeliveryChargeActive.value == Status.inactive ? false : true;
      constantModel.value.isDriverDocumentVerification = isDriverActive.value == Status.inactive ? false : true;

      globalValueModel.value.deliveryCharge = DriverDeliveryChargeModel(
        fareMinimumCharge: fareMinimumChargeController.value.text,
        farPerKm: farePerKmController.value.text,
        minimumChargeWithinKm: minimumChargeWithinKmController.value.text,
      );
      globalValueModel.value.radius = globalRadiusController.value.text;
      globalValueModel.value.driverLocationUpdate = globalDriverLocationUpdateController.value.text;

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

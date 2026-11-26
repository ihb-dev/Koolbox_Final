import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/batching_setting_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BatchingSettingController extends GetxController {
  RxBool isLoading = false.obs;

  RxString title = "Driver Batching Settings".tr.obs;

  // Count limits
  Rx<TextEditingController> maxOrdersPerDriverController = TextEditingController().obs;
  Rx<TextEditingController> minOrderAmountController = TextEditingController().obs;
  // Distance gates
  Rx<TextEditingController> restaurantPickupRadiusController = TextEditingController().obs;
  Rx<TextEditingController> customerDropDetourController = TextEditingController().obs;
  Rx<TextEditingController> driverToRestaurantRadiusController = TextEditingController().obs;

  // Time gates
  Rx<TextEditingController> maxPrepTimeGapController = TextEditingController().obs;

  Rx<Status> isActive = Status.active.obs;

  Rx<BatchingSettingModel> batchingSettingModel = BatchingSettingModel().obs;

  @override
  void onInit() {
    // Sensible defaults so the screen never renders empty.
    maxOrdersPerDriverController.value.text = "2";
    minOrderAmountController.value.text = "200";
    restaurantPickupRadiusController.value.text = "1.0";
    customerDropDetourController.value.text = "2.0";
    driverToRestaurantRadiusController.value.text = "1.5";
    maxPrepTimeGapController.value.text = "5";

    isLoading.value = true;
    getData();
    isLoading.value = false;
    super.onInit();
  }

  Future<void> getData() async {
    await FireStoreUtils.getBatchingSetting().then((value) {
      if (value != null) {
        batchingSettingModel.value = value;
        maxOrdersPerDriverController.value.text = value.maxOrdersPerDriver ?? "2";
        minOrderAmountController.value.text = value.minOrderAmountForBatching ?? "200";
        restaurantPickupRadiusController.value.text = value.restaurantPickupRadius ?? "1.0";
        customerDropDetourController.value.text = value.customerDropDetourRadius ?? "2.0";
        driverToRestaurantRadiusController.value.text = value.driverToRestaurantRadius ?? "1.5";
        maxPrepTimeGapController.value.text = value.maxPrepTimeGapMinutes ?? "5";
        isActive.value = value.isActive == true ? Status.active : Status.inactive;
      }
    });
  }

  String? _validatePositiveNumber(String value, String label) {
    if (value.trim().isEmpty) return "Please enter $label.";
    final n = double.tryParse(value.trim());
    if (n == null || n <= 0) return "$label must be greater than 0.";
    return null;
  }

  Future<void> saveData() async {
    final checks = [
      _validatePositiveNumber(maxOrdersPerDriverController.value.text, "Max Orders Per Driver"),
      _validatePositiveNumber(restaurantPickupRadiusController.value.text, "Restaurant Pickup Radius"),
      _validatePositiveNumber(customerDropDetourController.value.text, "Customer Detour Radius"),
      _validatePositiveNumber(driverToRestaurantRadiusController.value.text, "Driver-to-Restaurant Radius"),
      _validatePositiveNumber(maxPrepTimeGapController.value.text, "Max Prep Time Gap"),
    ];
    for (final err in checks) {
      if (err != null) {
        ShowToastDialog.errorToast(err.tr);
        return;
      }
    }

    try {
      Constant.waitingLoader();
      batchingSettingModel.value
        ..isActive = isActive.value == Status.active
        ..maxOrdersPerDriver = maxOrdersPerDriverController.value.text.trim()
        ..minOrderAmountForBatching = minOrderAmountController.value.text.trim()
        ..restaurantPickupRadius = restaurantPickupRadiusController.value.text.trim()
        ..customerDropDetourRadius = customerDropDetourController.value.text.trim()
        ..driverToRestaurantRadius = driverToRestaurantRadiusController.value.text.trim()
        ..maxPrepTimeGapMinutes = maxPrepTimeGapController.value.text.trim();

      await FireStoreUtils.setBatchingSetting(batchingSettingModel.value);
      ShowToastDialog.successToast("Information Saved".tr);
    } catch (e) {
      ShowToastDialog.errorToast("Something went wrong".tr);
    } finally {
      Get.back();
    }
  }
}

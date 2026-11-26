// ignore_for_file: deprecated_member_use

import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/constant_model.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppThemeController extends GetxController {
  Rx<TextEditingController> appNameController = TextEditingController().obs;
  Rx<TextEditingController> customerColourCodeController = TextEditingController().obs;
  Rx<TextEditingController> restaurantColourCodeController = TextEditingController().obs;
  Rx<TextEditingController> driverColourCodeController = TextEditingController().obs;

  Rx<Color> customerSelectedColor = AppThemeData.primary500.obs;
  Rx<Color> driverSelectedColor = const Color(0xff04BF55).obs;
  Rx<Color> restaurantSelectedColor = const Color(0xffF24A4A).obs;

  Rx<TextEditingController> customerAppMinVersionController = TextEditingController(text: '1.0.0').obs;
  Rx<TextEditingController> driverAppMinVersionController = TextEditingController(text: '1.0.0').obs;
  Rx<TextEditingController> restaurantAppMinVersionController = TextEditingController(text: '1.0.0').obs;

  Rx<ConstantModel> constantModel = ConstantModel().obs;

  RxString title = "App Theme".tr.obs;

  RxBool isLoading = true.obs;

  @override
  void onInit() {
    getData();

    super.onInit();
  }

  Future<void> getData() async {
    await getSettingData();
    isLoading.value = false;
  }

  Future<void> getSettingData() async {
    await FireStoreUtils.getGeneralSetting().then((value) {
      if (value != null) {
        constantModel.value = value;
        customerColourCodeController.value.text = constantModel.value.customerAppColor!;
        restaurantColourCodeController.value.text = constantModel.value.restaurantAppColor!;
        driverColourCodeController.value.text = constantModel.value.driverAppColor!;
        appNameController.value.text = constantModel.value.appName!;
        customerSelectedColor.value = HexColor.fromHex(customerColourCodeController.value.text);
        restaurantSelectedColor.value = HexColor.fromHex(restaurantColourCodeController.value.text);
        driverSelectedColor.value = HexColor.fromHex(driverColourCodeController.value.text);
        customerAppMinVersionController.value.text = constantModel.value.customerAppMinVersion ?? '1.0.0';
        driverAppMinVersionController.value.text = constantModel.value.driverAppMinVersion ?? '1.0.0';
        restaurantAppMinVersionController.value.text = constantModel.value.restaurantAppMinVersion ?? '1.0.0';
      }
    });
  }

  Future<void> saveSettingData() async {
    if (appNameController.value.text.isEmpty) {
      ShowToastDialog.errorToast("App name is required.".tr);
      return;
    } else if (customerColourCodeController.value.text.isEmpty) {
      ShowToastDialog.errorToast("Please select your app’s primary colors".tr);
      return;
    } else if (restaurantColourCodeController.value.text.isEmpty) {
      ShowToastDialog.errorToast("Please choose colors for the restaurant app.".tr);
      return;
    } else if (driverColourCodeController.value.text.isEmpty) {
      ShowToastDialog.errorToast("Please choose colors for the driver app.".tr);
      return;
    }
    try {
      Constant.waitingLoader();
      constantModel.value.appName = appNameController.value.text;
      constantModel.value.customerAppColor = customerColourCodeController.value.text;
      constantModel.value.restaurantAppColor = restaurantColourCodeController.value.text;
      constantModel.value.driverAppColor = driverColourCodeController.value.text;
      constantModel.value.customerAppMinVersion = customerAppMinVersionController.value.text;
      constantModel.value.restaurantAppMinVersion = restaurantAppMinVersionController.value.text;
      constantModel.value.driverAppMinVersion = driverAppMinVersionController.value.text;

      await FireStoreUtils.setGeneralSetting(constantModel.value);
      ShowToastDialog.successToast("Information saved successfully.".tr);
    } catch (e) {
      ShowToastDialog.errorToast("Something went wrong".tr);
    } finally {
      Get.back();
    }
  }
}

extension HexColor on Color {
  static Color fromHex(String hexString) {
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  String toHex({bool leadingHashSign = true}) => '${leadingHashSign ? '#' : ''}'
      '${alpha.toRadixString(16).padLeft(2, '0')}'
      '${red.toRadixString(16).padLeft(2, '0')}'
      '${green.toRadixString(16).padLeft(2, '0')}'
      '${blue.toRadixString(16).padLeft(2, '0')}';
}

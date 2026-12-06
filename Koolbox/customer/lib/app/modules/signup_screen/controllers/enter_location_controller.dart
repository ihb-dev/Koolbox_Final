import 'dart:convert';
import 'dart:developer' as developer;

import 'package:customer/app/models/add_address_model.dart';
import 'package:customer/app/models/location_lat_lng.dart';
import 'package:customer/app/modules/dashboard_screen/views/dashboard_screen_view.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:customer/utils/preferences.dart';
import 'package:customer/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';

class EnterLocationController extends GetxController {
  Rx<TextEditingController> addressController = TextEditingController().obs;
  Rx<AddAddressModel> addAddressModel = AddAddressModel().obs;

  Future<void> getUserLocation() async {
    Constant.checkPermission(() async {
      ShowToastDialog.showLoader("Please Wait..".tr);

      try {
        final position = await Utils.getCurrentLocation();

        final placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isEmpty) {
          throw Exception("No address found for current location".tr);
        }

        final placeMark = placemarks.first;

        final fullAddress =
            "${placeMark.name ?? ''}, ${placeMark.subLocality ?? ''}, "
            "${placeMark.locality ?? ''}, ${placeMark.administrativeArea ?? ''}, "
            "${placeMark.postalCode ?? ''}, ${placeMark.country ?? ''}";

        addressController.value.text = fullAddress;

        addAddressModel.value = AddAddressModel(
            id: Constant.getUuid(),
            address: fullAddress,
            landmark: placeMark.subLocality ?? '',
            locality: placeMark.locality ?? '',
            addressAs: "Home",
            isDefault: true,
            name: Constant.userModel?.fullNameString() ?? '',
            location: LocationLatLng(
              latitude: position.latitude,
              longitude: position.longitude,
            ));

        // 🔹 Update global constant
        Constant.currentLocation.value = addAddressModel.value;

        // 🔹 Save address if user logged in
        if (await FireStoreUtils.isLogin()) {
          await saveAddress();
        } else {
          await Preferences.setString(Preferences.selectedAddressKey,
              jsonEncode(addAddressModel.value.toJson()));
        }

        ShowToastDialog.closeLoader();
        Get.offAll(() => DashboardScreenView());
      } catch (e, stackTrace) {
        developer.log("❌ Error in getUserLocation",
            error: e, stackTrace: stackTrace);

        // Never substitute an unrelated location when GPS or geocoding fails.
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast(
            'Unable to determine your location. Please try again or enter it manually.'
                .tr);
      }
    });
  }

  Future<void> saveAddress() async {
    try {
      final user = Constant.userModel;
      if (user == null) return;
      user.addAddresses ??= [];
      user.addAddresses!.add(addAddressModel.value);

      final result = await FireStoreUtils.updateUser(user);

      ShowToastDialog.closeLoader();

      if (result == true) {
        Constant.userModel = await FireStoreUtils.getUserProfile(
            FireStoreUtils.getCurrentUid()!);
      } else {
        ShowToastDialog.showToast(
            "Failed to save address. Please try again.".tr);
      }
    } catch (e, stackTrace) {
      developer.log("Error in saveAddress: $e", stackTrace: stackTrace);
    }
  }
}

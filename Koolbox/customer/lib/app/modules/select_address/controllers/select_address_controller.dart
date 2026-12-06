// ignore_for_file: depend_on_referenced_packages

import 'dart:developer' as developer;
import 'dart:developer';

import 'package:customer/app/models/add_address_model.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SelectAddressController extends GetxController {
  RxBool isLoading = true.obs;
  Rx<AddAddressModel> selectedAddress = AddAddressModel().obs;

  GlobalKey<FormState> selectAddressFormKey = GlobalKey<FormState>();

  RxList<AddAddressModel> addAddressModelList = <AddAddressModel>[].obs;
  Rx<TextEditingController> addressController = TextEditingController().obs;
  Rx<TextEditingController> locationController = TextEditingController().obs;
  Rx<AddAddressModel> addAddressModel = AddAddressModel().obs;
  RxString addressAs = 'Home'.obs;

  @override
  onInit() async {
    await getData();
    if (addAddressModelList.isNotEmpty) {
      selectedAddress.value = addAddressModelList.firstWhere(
        (address) => address.isDefault == true,
        orElse: () => addAddressModelList[0], // fallback
      );
    }
    super.onInit();
  }

  Future<void> getData() async {
    isLoading.value = true;
    try {
      if (FireStoreUtils.getCurrentUid() != null) {
        final userProfile = await FireStoreUtils.getUserProfile(
            FireStoreUtils.getCurrentUid()!);
        if (userProfile != null && userProfile.addAddresses != null) {
          addAddressModelList.value = userProfile.addAddresses!;
          log("addressList :::::::::${addAddressModelList.length}");
        }
      }
    } catch (e, stack) {
      developer.log(
        'Error getting addresses: ',
        error: e,
        stackTrace: stack,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveAddress(AddAddressModel addressModel) async {
    isLoading.value = true;

    try {
      addressModel.id ??= Constant.getUuid();

      final user = Constant.userModel;
      if (user == null) {
        isLoading.value = false;
        return;
      }

      user.addAddresses ??= [];

      // ✅ Prevent duplicate (same id)
      user.addAddresses!.removeWhere((e) => e.id == addressModel.id);

      user.addAddresses!.add(addressModel);

      bool? updated = await FireStoreUtils.updateUser(user);

      if (updated == true) {
        Constant.userModel = await FireStoreUtils.getUserProfile(
          FireStoreUtils.getCurrentUid()!,
        );
      }

      await getData();
    } catch (e, stack) {
      developer.log('Error saving address: ', error: e, stackTrace: stack);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateAddress(
      String addressId, AddAddressModel addressModel) async {
    try {
      final user = Constant.userModel;
      if (user == null) return;
      final list = user.addAddresses ?? [];

      for (int i = 0; i < list.length; i++) {
        if (list[i].id == addressId) {
          final old = list[i];

          list[i] = addressModel
            ..id = addressId
            ..location = addressModel.location ?? old.location
            ..locality = addressModel.locality ?? old.locality
            ..landmark = addressModel.landmark ?? old.landmark;

          break;
        }
      }

      await FireStoreUtils.updateUser(user);
      Constant.userModel = await FireStoreUtils.getUserProfile(
        FireStoreUtils.getCurrentUid()!,
      );

      await getData();
    } catch (e, stack) {
      developer.log('Error updating address: ', error: e, stackTrace: stack);
    }
  }
}

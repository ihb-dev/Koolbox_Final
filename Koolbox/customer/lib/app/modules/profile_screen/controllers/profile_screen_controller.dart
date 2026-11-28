// ignore_for_file: depend_on_referenced_packages

import 'dart:developer' as developer;

import 'package:customer/app/models/user_model.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:get/get.dart';

class ProfileScreenController extends GetxController {
  Rx<UserModel> userModel = UserModel().obs;

  RxBool isLoading = true.obs;

  @override
  void onInit() {
    getData();
    super.onInit();
  }

  Future<void> getData() async {
    try {
      if (FireStoreUtils.getCurrentUid() != null) {
        final user = await FireStoreUtils.getUserProfile(FireStoreUtils.getCurrentUid().toString());
        if (user != null) {
          userModel.value = user;
        }
        update();
      }
    } catch (e, stack) {
      developer.log("Error getting user data: $e", stackTrace: stack);
    } finally {
      isLoading.value = false;
    }
  }
}

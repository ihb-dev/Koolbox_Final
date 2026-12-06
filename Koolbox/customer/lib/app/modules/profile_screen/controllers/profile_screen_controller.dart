// ignore_for_file: depend_on_referenced_packages

import 'dart:developer' as developer;

import 'dart:async';

import 'package:customer/app/models/user_model.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/collection_name.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:get/get.dart';

class ProfileScreenController extends GetxController {
  Rx<UserModel> userModel = UserModel().obs;

  RxBool isLoading = true.obs;
  RxBool hasProfile = false.obs;

  @override
  void onInit() {
    getData();
    super.onInit();
  }

  Future<void> getData() async {
    isLoading.value = true;
    hasProfile.value = false;
    final uid = FireStoreUtils.getCurrentUid();
    try {
      if (uid == null) return;
      final snapshot = await FireStoreUtils.fireStore
          .collection(CollectionName.customers)
          .doc(uid)
          .get()
          .timeout(const Duration(seconds: 15));
      if (FireStoreUtils.getCurrentUid() != uid) return;
      final data = snapshot.data();
      final user = data == null ? null : UserModel.fromJson(data);
      final cached = Constant.userModel;
      final profile = user ?? (cached?.id == uid ? cached : null);
      if (profile != null) {
        userModel.value = profile;
        Constant.userModel = profile;
        hasProfile.value = true;
      }
    } catch (e, stack) {
      developer.log("Error getting user data", error: e, stackTrace: stack);
      final cached = Constant.userModel;
      if (uid != null &&
          FireStoreUtils.getCurrentUid() == uid &&
          cached?.id == uid) {
        userModel.value = cached!;
        hasProfile.value = true;
      }
    } finally {
      isLoading.value = false;
    }
  }
}

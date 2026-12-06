import 'dart:developer';
import 'dart:io';

import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/extension/string_extensions.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class EditProfileScreenController extends GetxController {
  GlobalKey<FormState> editProfileFormKey = GlobalKey<FormState>();
  Rx<TextEditingController> firstNameController = TextEditingController().obs;
  Rx<TextEditingController> lastNameController = TextEditingController().obs;
  Rx<TextEditingController> emailController = TextEditingController().obs;
  Rx<TextEditingController> mobileNumberController =
      TextEditingController().obs;
  Rx<String?> countryCode = Constant.countryCode.obs;
  Rx<bool> isLoading = false.obs;
  RxString profileImage = "".obs;
  final ImagePicker imagePicker = ImagePicker();

  @override
  void onInit() {
    getData();
    super.onInit();
  }

  Future<void> getData() async {
    final user = Constant.userModel;
    if (user == null) return;
    firstNameController.value.text = user.firstName ?? "";
    lastNameController.value.text = user.lastName ?? "";
    emailController.value.text = user.email ?? "";
    mobileNumberController.value.text = user.phoneNumber ?? "";
    countryCode.value = user.countryCode ?? "";
    profileImage.value = user.profilePic ?? "";
  }

  Future<void> updateProfile() async {
    ShowToastDialog.showLoader("Please Wait..".tr);
    if (profileImage.value.isNotEmpty &&
        Constant.hasValidUrl(profileImage.value) == false) {
      profileImage.value = await Constant.uploadImageToFireStorage(
        File(profileImage.value),
        "profileImage/${FireStoreUtils.getCurrentUid()}",
        File(profileImage.value).path.split('/').last,
      );
    }

    // await upLoadImageToFireStore();
    final user = Constant.userModel;
    if (user == null) {
      ShowToastDialog.closeLoader();
      return;
    }
    user.profilePic = profileImage.value;
    user.firstName = firstNameController.value.text;
    user.lastName = lastNameController.value.text;
    user.email = emailController.value.text;
    user.countryCode = countryCode.value;
    user.phoneNumber = mobileNumberController.value.text;
    user.slug = Constant.fullNameString(
            firstNameController.value.text, lastNameController.value.text)
        .toSlug(delimiter: "-");
    user.searchNameKeywords = Constant.generateKeywords(user.fullNameString());
    user.searchEmailKeywords =
        Constant.generateKeywords(emailController.value.text);

    final updatedUser = await FireStoreUtils.updateUser(user);
    if (updatedUser) {
      firstNameController.value.clear();
      lastNameController.value.clear();
      emailController.value.clear();
      mobileNumberController.value.clear();
      ShowToastDialog.showToast("Saved successfully.".tr);
      Get.back();
      ShowToastDialog.closeLoader();
    } else {
      ShowToastDialog.showToast("Failed to update profile.".tr);
      ShowToastDialog.closeLoader();
    }
  }

  Future<void> pickFile({required ImageSource source}) async {
    isLoading.value = true;
    try {
      XFile? image =
          await imagePicker.pickImage(source: source, imageQuality: 100);
      if (image == null) return;

      Get.back();

      profileImage.value = image.path;
    } catch (e) {
      log("Error picking image: $e");
    }
    isLoading.value = false;
  }
}

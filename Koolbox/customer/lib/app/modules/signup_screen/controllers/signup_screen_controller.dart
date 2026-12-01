// ignore_for_file: invalid_return_type_for_catch_error, depend_on_referenced_packages

import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:crypto/crypto.dart';
import 'package:customer/app/models/add_address_model.dart';
import 'package:customer/app/models/referral_model.dart';
import 'package:customer/app/models/user_model.dart';
import 'package:customer/app/modules/signup_screen/views/account_created_view.dart';
import 'package:customer/app/widget/permission_dialog.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/extension/string_extensions.dart';
import 'package:customer/services/email_template_service.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:customer/utils/notification_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

class SignupScreenController extends GetxController {
  GlobalKey<FormState> signUpFormKey = GlobalKey<FormState>();
  Rx<UserModel> userModel = UserModel().obs;
  Rx<TextEditingController> firstNameController = TextEditingController().obs;
  Rx<TextEditingController> lastNameController = TextEditingController().obs;
  Rx<TextEditingController> emailController = TextEditingController().obs;
  Rx<TextEditingController> mobileNumberController =
      TextEditingController().obs;
  Rx<TextEditingController> passwordController = TextEditingController().obs;
  Rx<TextEditingController> confirmPasswordController =
      TextEditingController().obs;
  Rx<TextEditingController> addressController = TextEditingController().obs;
  Rx<TextEditingController> referralCodeController =
      TextEditingController().obs;
  Rx<String?> countryCode = (Constant.countryCode ?? '+213').obs;
  RxBool isPasswordVisible = true.obs;
  RxString loginType = "".obs;
  RxBool isFirstButtonEnabled = false.obs;

  Rx<AddAddressModel> addAddressModel = AddAddressModel().obs;

  @override
  void onInit() {
    getArgument();
    super.onInit();
  }

  void checkFieldsFilled() {
    try {
      isFirstButtonEnabled.value = loginType.value == Constant.emailLoginType
          ? firstNameController.value.text.isNotEmpty &&
              lastNameController.value.text.isNotEmpty &&
              mobileNumberController.value.text.isNotEmpty &&
              emailController.value.text.isNotEmpty &&
              passwordController.value.text.isNotEmpty &&
              confirmPasswordController.value.text.isNotEmpty
          : firstNameController.value.text.isNotEmpty &&
              lastNameController.value.text.isNotEmpty &&
              mobileNumberController.value.text.isNotEmpty &&
              emailController.value.text.isNotEmpty;
    } catch (e, stack) {
      developer.log("Error checking fields: $e", stackTrace: stack);
    }
  }

  Future<void> getArgument() async {
    try {
      dynamic argumentData = Get.arguments;
      if (argumentData != null) {
        if (argumentData['type'] != null) {
          loginType.value = argumentData['type'];
        } else if (argumentData['userModel'] != null) {
          userModel.value = argumentData['userModel'] as UserModel;
          loginType.value = userModel.value.loginType!;
        }
        if (loginType.value == Constant.phoneLoginType) {
          mobileNumberController.value.text =
              userModel.value.phoneNumber.toString();
          countryCode.value = userModel.value.countryCode.toString();
        } else if (loginType.value == Constant.googleLoginType ||
            loginType.value == Constant.appleLoginType) {
          emailController.value.text = userModel.value.email ?? '';
          countryCode.value = Constant.countryCode ?? '+213';
        }
      }
      update();
    } catch (e, stack) {
      developer.log("Error getting arguments: $e", stackTrace: stack);
    }
  }

  Future<UserCredential?> signUpEmailWithPass(
      String email, String password) async {
    return await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> saveData() async {
    ShowToastDialog.showLoader("Please Wait..".tr);
    try {
      String firstTwoChar = String.fromCharCodes(
          firstNameController.value.text.trim().runes.take(2)).toUpperCase();

      userModel.value.firstName = firstNameController.value.text.trim();
      userModel.value.lastName = lastNameController.value.text.trim();
      userModel.value.slug = Constant.fullNameString(
              firstNameController.value.text, lastNameController.value.text)
          .toSlug(delimiter: "-");
      userModel.value.email = emailController.value.text;
      userModel.value.password = passwordController.value.text;
      userModel.value.countryCode = countryCode.value;
      userModel.value.phoneNumber = mobileNumberController.value.text;
      userModel.value.profilePic ??= '';
      userModel.value.createdAt = Timestamp.now();
      userModel.value.isActive = true;
      userModel.value.walletAmount = "0.0";
      userModel.value.userType = Constant.user;
      userModel.value.searchEmailKeywords =
          Constant.generateKeywords(emailController.value.text);
      userModel.value.searchNameKeywords =
          Constant.generateKeywords(userModel.value.fullNameString());

      if (referralCodeController.value.text.isNotEmpty) {
        bool isReferralValid = await FireStoreUtils.checkReferralCodeValidOrNot(
            referralCodeController.value.text);
        if (!isReferralValid) {
          ShowToastDialog.closeLoader();
          ShowToastDialog.showToast("Invalid Referral Code".tr);
          return;
        }

        final referralUser = await FireStoreUtils.getReferralUserByCode(
            referralCodeController.value.text);
        if (referralUser != null) {
          await addReferralAmount(
              referralUser.userId.toString(), referralUser.role.toString());
          await FireStoreUtils.referralAdd(ReferralModel(
            userId: FireStoreUtils.getCurrentUid(),
            referralBy: referralUser.userId,
            role: Constant.user,
            referralRole: referralUser.role,
            referralCode: Constant.getReferralCode(firstTwoChar),
          ));
        } else {
          await FireStoreUtils.referralAdd(ReferralModel(
            userId: FireStoreUtils.getCurrentUid(),
            referralBy: "",
            role: Constant.user,
            referralRole: "",
            referralCode: Constant.getReferralCode(firstTwoChar),
          ));
        }
      } else {
        await FireStoreUtils.referralAdd(ReferralModel(
          userId: FireStoreUtils.getCurrentUid(),
          referralBy: "",
          role: Constant.user,
          referralRole: "",
          referralCode: Constant.getReferralCode(firstTwoChar),
        ));
      }

      bool? success = await FireStoreUtils.addUser(userModel.value);
      if (success == true) {
        Constant.userModel = await FireStoreUtils.getUserProfile(
            FireStoreUtils.getCurrentUid()!);
        final referralCode = referralCodeController.value.text.trim();
        if (referralCode.isNotEmpty) {
          await EmailTemplateService.sendEmail(
            type: "refer_and_earn",
            referralCode: referralCode,
          );
        }
        if (FirebaseAuth.instance.currentUser?.email != null) {
          await EmailTemplateService.sendEmail(type: "signup");
        }
        Get.offAll(const AccountCreatedView());
      } else {
        ShowToastDialog.showToast("Failed to save user data.".tr);
      }
    } catch (e, stack) {
      developer.log("Error saving data: $e", stackTrace: stack);
    } finally {
      ShowToastDialog.closeLoader();
    }
  }

  Future<void> signUp() async {
    String email = emailController.value.text.trim();
    String password = passwordController.value.text.trim();

    ShowToastDialog.showLoader("Please Wait..".tr);

    try {
      final value = await signUpEmailWithPass(email, password);

      if (value?.user?.uid == null) {
        throw Exception("User ID is null".tr);
      }

      String fcmToken = await NotificationService.getToken();
      String firstTwoChar = String.fromCharCodes(
          firstNameController.value.text.trim().runes.take(2)).toUpperCase();

      userModel.value.id = value!.user!.uid;
      userModel.value.firstName = firstNameController.value.text.trim();
      userModel.value.lastName = lastNameController.value.text.trim();
      userModel.value.slug = Constant.fullNameString(
              firstNameController.value.text, lastNameController.value.text)
          .toSlug(delimiter: "-");
      userModel.value.loginType = Constant.emailLoginType;
      userModel.value.email = email;
      userModel.value.password = password;
      userModel.value.countryCode = countryCode.value;
      userModel.value.phoneNumber = mobileNumberController.value.text;
      userModel.value.profilePic = '';
      userModel.value.fcmToken = fcmToken;
      userModel.value.createdAt = Timestamp.now();
      userModel.value.isActive = true;
      userModel.value.walletAmount = "0.0";
      userModel.value.userType = Constant.user;
      userModel.value.searchEmailKeywords =
          Constant.generateKeywords(emailController.value.text);
      userModel.value.searchNameKeywords =
          Constant.generateKeywords(userModel.value.fullNameString());

      if (referralCodeController.value.text.isNotEmpty) {
        bool isReferralValid = await FireStoreUtils.checkReferralCodeValidOrNot(
            referralCodeController.value.text);
        if (!isReferralValid) {
          ShowToastDialog.closeLoader();
          ShowToastDialog.showToast("Invalid Referral Code".tr);
          return;
        }

        final referralUser = await FireStoreUtils.getReferralUserByCode(
            referralCodeController.value.text);

        if (referralUser != null) {
          await addReferralAmount(
              referralUser.userId.toString(), referralUser.role.toString());
          await FireStoreUtils.referralAdd(ReferralModel(
              userId: FireStoreUtils.getCurrentUid(),
              referralBy: referralUser.userId,
              role: Constant.user,
              referralRole: referralUser.role,
              referralCode: Constant.getReferralCode(firstTwoChar)));
        } else {
          await FireStoreUtils.referralAdd(ReferralModel(
            userId: FireStoreUtils.getCurrentUid(),
            referralBy: "",
            role: Constant.user,
            referralRole: "",
            referralCode: Constant.getReferralCode(firstTwoChar),
          ));
        }
      } else {
        await FireStoreUtils.referralAdd(ReferralModel(
          userId: FireStoreUtils.getCurrentUid(),
          referralBy: "",
          role: Constant.user,
          referralRole: "",
          referralCode: Constant.getReferralCode(firstTwoChar),
        ));
      }

      bool? updated = await FireStoreUtils.updateUser(userModel.value);

      if (updated == true) {
        Constant.userModel = await FireStoreUtils.getUserProfile(
            FireStoreUtils.getCurrentUid()!);
        final referralCode = referralCodeController.value.text.trim();
        if (referralCode.isNotEmpty) {
          await EmailTemplateService.sendEmail(
            type: "refer_and_earn",
            referralCode: referralCode,
          );
        }
        await EmailTemplateService.sendEmail(type: "signup");
        Get.offAll(const AccountCreatedView());
      } else {
        ShowToastDialog.showToast("Failed to update user data.".tr);
      }
    } on FirebaseAuthException catch (e) {
      developer.log("FirebaseAuthException during sign up: ${e.code}");
      String message;
      switch (e.code) {
        case 'email-already-in-use':
          message = "This email is already in use.".tr;
          break;
        case 'invalid-email':
          message = "The email address is not valid.".tr;
          break;
        case 'weak-password':
          message = "The password is too weak.".tr;
          break;
        default:
          message = "Authentication error: ${e.message}";
      }
      ShowToastDialog.showToast(message);
    } finally {
      ShowToastDialog.closeLoader();
    }
  }

  Future<void> addReferralAmount(String userId, String role) async {
    developer.log(
        "Referral wallet credit is disabled until a trusted server function is implemented.");
  }

  Future<void> saveAddress() async {
    try {
      final user = Constant.userModel;
      if (user == null) return;
      user.addAddresses ??= [];
      user.addAddresses!.add(addAddressModel.value);
      bool? success = await FireStoreUtils.updateUser(user);
      ShowToastDialog.closeLoader();

      if (success == true) {
        Constant.userModel = await FireStoreUtils.getUserProfile(
            FireStoreUtils.getCurrentUid()!);
      } else {
        ShowToastDialog.showToast("Failed to save address.".tr);
      }
    } catch (e, stack) {
      developer.log("Error saving address: $e", stackTrace: stack);
      ShowToastDialog.closeLoader();
    }
  }

  void checkPermission(Function() onTap) async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        ShowToastDialog.showToast(
            "You have to allow location permission to use your location".tr);
      } else if (permission == LocationPermission.deniedForever) {
        showDialog(
          context: Get.context!,
          builder: (BuildContext context) {
            return const PermissionDialog();
          },
        );
      } else {
        onTap();
      }
    } catch (e, stack) {
      developer.log("Error checking location permission: $e",
          stackTrace: stack);
    }
  }

  String generateNonce([int length = 32]) {
    try {
      const charset =
          '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
      final random = Random.secure();
      return List.generate(
          length, (_) => charset[random.nextInt(charset.length)]).join();
    } catch (e, stack) {
      developer.log("Error generating nonce: $e", stackTrace: stack);
      return '';
    }
  }

  /// Returns the sha256 hash of [input] in hex notation.
  String sha256ofString(String input) {
    try {
      final bytes = utf8.encode(input);
      final digest = sha256.convert(bytes);
      return digest.toString();
    } catch (e, stack) {
      developer.log("Error generating SHA256 hash: $e", stackTrace: stack);
      return '';
    }
  }
}

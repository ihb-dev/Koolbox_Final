// ignore_for_file: invalid_return_type_for_catch_error, depend_on_referenced_packages

import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:crypto/crypto.dart';
import 'package:customer/app/models/add_address_model.dart';
import 'package:customer/app/models/user_model.dart';
import 'package:customer/app/modules/account_disabled_screen.dart';
import 'package:customer/app/modules/dashboard_screen/views/dashboard_screen_view.dart';
import 'package:customer/app/modules/signup_screen/views/account_created_view.dart';
import 'package:customer/app/widget/permission_dialog.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/extension/string_extensions.dart';
import 'package:customer/services/email_template_service.dart';
import 'package:customer/services/customer_profile.dart';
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
          final email = argumentData['email'];
          if (email is String) emailController.value.text = email;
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

  bool _profileSaveInProgress = false;

  Future<void> saveData() async {
    final authUser = FirebaseAuth.instance.currentUser;
    if (authUser == null || userModel.value.id != authUser.uid) {
      ShowToastDialog.showToast(
          'Unable to save your profile. Sign in and try again.'.tr);
      return;
    }
    final authUid = authUser.uid;
    if (_profileSaveInProgress) return;
    if (referralCodeController.value.text.trim().isNotEmpty) {
      ShowToastDialog.showToast(
        'Referral codes are temporarily unavailable. Please remove the code to continue.'
            .tr,
      );
      return;
    }

    final loginType = userModel.value.loginType;
    final expectedProvider = switch (loginType) {
      'phone' => 'phone',
      'google' => 'google.com',
      'apple' => 'apple.com',
      _ => null,
    };
    if (expectedProvider == null ||
        !authUser.providerData
            .any((provider) => provider.providerId == expectedProvider)) {
      ShowToastDialog.showToast(
          'Unable to save your profile. Sign in and try again.'.tr);
      return;
    }

    _profileSaveInProgress = true;
    ShowToastDialog.showLoader("Please Wait..".tr);
    try {
      final firstName = firstNameController.value.text.trim();
      final lastName = lastNameController.value.text.trim();
      final email = emailController.value.text.trim();
      var fcmToken = userModel.value.fcmToken ?? '';
      try {
        final currentToken = await NotificationService.getToken()
            .timeout(const Duration(seconds: 5));
        if (currentToken.isNotEmpty) fcmToken = currentToken;
      } catch (e) {
        developer.log('Unable to read notification token during signup',
            error: e);
      }
      final candidate = UserModel(
        id: authUid,
        firstName: firstName,
        lastName: lastName,
        slug:
            Constant.fullNameString(firstName, lastName).toSlug(delimiter: "-"),
        email: email,
        loginType: loginType,
        userType: Constant.user,
        countryCode: countryCode.value,
        phoneNumber: mobileNumberController.value.text.trim(),
        profilePic: userModel.value.profilePic ?? '',
        fcmToken: fcmToken,
        createdAt: Timestamp.now(),
        isActive: true,
        walletAmount: '0.0',
        rewardPoints: '0',
      );
      candidate.searchEmailKeywords = Constant.generateKeywords(email);
      candidate.searchNameKeywords =
          Constant.generateKeywords(candidate.fullNameString());

      // Create-only transaction: a delayed or repeated signup submission must
      // never reactivate an account or reset its wallet, rewards, or addresses.
      final result = await ensureCustomerProfile(
        FireStoreUtils.fireStore,
        authUid,
        candidate,
      ).timeout(const Duration(seconds: 20));
      if (FirebaseAuth.instance.currentUser?.uid != authUid) {
        throw StateError('Authentication changed during profile setup.');
      }
      Constant.userModel = result.profile;
      if (result.profile.isActive != true) {
        Get.offAll(() => AccountDisabledScreen());
        return;
      }

      if (!result.created) {
        try {
          await (Constant.getAddress() as Future<dynamic>)
              .timeout(const Duration(seconds: 5));
        } catch (e) {
          developer.log('Unable to restore selected address', error: e);
        }
        Get.offAll(() => DashboardScreenView());
        return;
      }

      if (authUser.email != null) {
        try {
          await EmailTemplateService.sendEmail(type: "signup")
              .timeout(const Duration(seconds: 5));
        } catch (e) {
          developer.log('Unable to send signup email', error: e);
        }
      }
      Get.offAll(() => AccountCreatedView());
    } catch (e, stack) {
      developer.log("Error saving customer profile",
          error: e, stackTrace: stack);
      ShowToastDialog.showToast(
          'Unable to save your profile. Sign in and try again.'.tr);
    } finally {
      ShowToastDialog.closeLoader();
      _profileSaveInProgress = false;
    }
  }

  bool _emailSignupInProgress = false;

  Future<void> signUp() async {
    if (_emailSignupInProgress) return;
    final email = emailController.value.text.trim();
    final password = passwordController.value.text;
    if (referralCodeController.value.text.trim().isNotEmpty) {
      ShowToastDialog.showToast(
          'Referral codes are temporarily unavailable. Please remove the code to continue.'
              .tr);
      return;
    }
    _emailSignupInProgress = true;
    ShowToastDialog.showLoader("Please Wait..".tr);
    String? errorMessage;
    try {
      final auth = FirebaseAuth.instance;
      var user = auth.currentUser;
      if (user != null) {
        if (user.email?.toLowerCase() != email.toLowerCase() ||
            !user.providerData
                .any((provider) => provider.providerId == 'password')) {
          errorMessage =
              'Please sign out of the current account before registering another account.';
          return;
        }
        // A retry can only repair the currently authenticated password account;
        // verify the password rather than trusting the email field alone.
        await user.reauthenticateWithCredential(
            EmailAuthProvider.credential(email: email, password: password));
      } else {
        final credential = await auth.createUserWithEmailAndPassword(
            email: email, password: password);
        user = credential.user;
      }
      if (user == null) throw StateError('Firebase did not return a user.');
      final uid = user.uid;
      var fcmToken = '';
      try {
        fcmToken = await NotificationService.getToken()
            .timeout(const Duration(seconds: 5));
      } catch (e) {
        developer.log('Unable to read notification token during signup',
            error: e);
      }
      final candidate = UserModel(
        id: uid,
        firstName: firstNameController.value.text.trim(),
        lastName: lastNameController.value.text.trim(),
        slug: Constant.fullNameString(
                firstNameController.value.text, lastNameController.value.text)
            .toSlug(delimiter: '-'),
        loginType: Constant.emailLoginType,
        email: user.email ?? email,
        fcmToken: fcmToken,
        countryCode: countryCode.value,
        phoneNumber: mobileNumberController.value.text.trim(),
        profilePic: '',
        createdAt: Timestamp.now(),
        isActive: true,
        walletAmount: '0.0',
        rewardPoints: '0',
        userType: Constant.user,
      );
      candidate.searchEmailKeywords =
          Constant.generateKeywords(candidate.email ?? '');
      candidate.searchNameKeywords =
          Constant.generateKeywords(candidate.fullNameString());
      final result =
          await ensureCustomerProfile(FireStoreUtils.fireStore, uid, candidate)
              .timeout(const Duration(seconds: 20));
      if (auth.currentUser?.uid != uid)
        throw StateError('Authentication changed during signup.');
      final profile = result.profile;
      Constant.userModel = profile;
      if (profile.isActive != true) {
        errorMessage = 'This user account has been disabled.';
        return;
      }
      if (result.created && user.email != null) {
        try {
          await EmailTemplateService.sendEmail(type: "signup")
              .timeout(const Duration(seconds: 5));
        } catch (e) {
          developer.log('Unable to send signup email', error: e);
        }
      }
      Get.offAll(() => AccountCreatedView());
    } on FirebaseAuthException catch (e) {
      developer.log('Email signup authentication failed', error: e.code);
      switch (e.code) {
        case 'email-already-in-use':
          errorMessage =
              'This email is already in use. Please sign in to continue.';
          break;
        case 'invalid-email':
          errorMessage = 'The email address is not valid.';
          break;
        case 'weak-password':
          errorMessage = 'The password is too weak.';
          break;
        case 'invalid-credential':
        case 'wrong-password':
          errorMessage = 'Invalid email or password. Please try again.';
          break;
        default:
          errorMessage =
              'Unable to sign up. Please check your connection and try again.';
      }
    } catch (e, stack) {
      developer.log('Could not save customer profile',
          error: e, stackTrace: stack);
      errorMessage = 'Unable to save your profile. Sign in and try again.';
    } finally {
      ShowToastDialog.closeLoader();
      _emailSignupInProgress = false;
      if (errorMessage != null) ShowToastDialog.showToast(errorMessage.tr);
    }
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

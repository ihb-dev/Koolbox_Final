// ignore_for_file: depend_on_referenced_packages

import 'dart:developer' as developer;
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:restaurant/app/models/driver_user_model.dart';
import 'package:restaurant/app/models/owner_model.dart';
import 'package:restaurant/app/models/referral_model.dart';
import 'package:restaurant/app/models/user_model.dart';
import 'package:restaurant/app/models/wallet_transaction_model.dart';
import 'package:restaurant/app/modules/signup_screen/views/account_created_view.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant/show_toast_dialogue.dart';
import 'package:restaurant/extension/string_extensions.dart';
import 'package:restaurant/services/email_template_service.dart';
import 'package:restaurant/utils/fire_store_utils.dart';
import 'package:restaurant/utils/notification_service.dart';

class SignupScreenController extends GetxController {
  Rx<TextEditingController> firstNameController = TextEditingController().obs;
  Rx<TextEditingController> lastNameController = TextEditingController().obs;
  Rx<TextEditingController> emailController = TextEditingController().obs;
  Rx<TextEditingController> mobileNumberController =
      TextEditingController().obs;
  Rx<TextEditingController> passwordController = TextEditingController().obs;
  Rx<TextEditingController> confirmPasswordController =
      TextEditingController().obs;
  Rx<TextEditingController> referralCodeController =
      TextEditingController().obs;
  Rx<String?> countryCode = Constant.countryCode.obs;
  RxBool isPasswordVisible = true.obs;
  RxBool isConfPasswordVisible = true.obs;
  RxString loginType = "".obs;
  Rx<OwnerModel> ownerModel = OwnerModel().obs;
  RxBool isFirstButtonEnabled = false.obs;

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
      developer.log(
        'Error in checkFieldsFilled: $e',
        error: e,
        stackTrace: stack,
      );
      isFirstButtonEnabled.value = false;
    }
  }

  Future<void> getArgument() async {
    try {
      dynamic argumentData = Get.arguments;
      if (argumentData != null) {
        if (argumentData['type'] != null) {
          loginType.value = argumentData['type'];
        } else if (argumentData['ownerModel'] != null) {
          ownerModel.value = await argumentData['ownerModel'];
          loginType.value = ownerModel.value.loginType!;
        }
        if (loginType.value == Constant.phoneLoginType) {
          mobileNumberController.value.text =
              ownerModel.value.phoneNumber.toString();
          countryCode.value = ownerModel.value.countryCode.toString();
        } else if (loginType.value == Constant.googleLoginType ||
            loginType.value == Constant.appleLoginType) {
          firstNameController.value.text =
              ownerModel.value.firstName.toString();
          emailController.value.text = ownerModel.value.email.toString();
          countryCode.value = Constant.countryCode;
        }
      }
      update();
    } catch (e, stack) {
      developer.log(
        'Error in getArgument: $e',
        error: e,
        stackTrace: stack,
      );
    }
  }

  Future<UserCredential> signUpEmailWithPass(
      String email, String password) async {
    return await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signUp() async {
    String email = emailController.value.text.trim();
    String password = passwordController.value.text.trim();

    ShowToastDialog.showLoader("Please Wait..".tr);
    try {
      UserCredential value = await signUpEmailWithPass(email, password);

      String fcmToken = await NotificationService.getToken();
      String firstTwoChar =
          firstNameController.value.text.substring(0, 2).toUpperCase();

      ownerModel.value.id = value.user!.uid;
      ownerModel.value.firstName = firstNameController.value.text.trim();
      ownerModel.value.lastName = lastNameController.value.text.trim();
      ownerModel.value.slug = Constant.fullNameString(
              firstNameController.value.text, lastNameController.value.text)
          .toSlug(delimiter: "-");
      ownerModel.value.loginType = Constant.emailLoginType;
      ownerModel.value.email = email;
      ownerModel.value.password = password;
      ownerModel.value.countryCode = countryCode.value;
      ownerModel.value.phoneNumber = mobileNumberController.value.text;
      ownerModel.value.profileImage = '';
      ownerModel.value.isOpen = false;
      ownerModel.value.fcmToken = fcmToken;
      ownerModel.value.createdAt = Timestamp.now();
      ownerModel.value.active = true;
      ownerModel.value.walletAmount = "0.0";
      ownerModel.value.userType = Constant.owner;
      ownerModel.value.vendorId = "";
      ownerModel.value.isVerified =
          Constant.isDocumentVerificationEnable == false ? true : false;
      ownerModel.value.searchNameKeywords =
          Constant.generateKeywords(ownerModel.value.fullNameString());
      ownerModel.value.searchEmailKeywords =
          Constant.generateKeywords(ownerModel.value.email.toString());

      if (referralCodeController.value.text.isNotEmpty) {
        bool isReferralValid = await FireStoreUtils.checkReferralCodeValidOrNot(
            referralCodeController.value.text);
        if (isReferralValid == true) {
          final referralUser = await FireStoreUtils.getReferralUserByCode(
              referralCodeController.value.text);
          if (referralUser != null) {
            await addReferralAmount(
                referralUser.userId.toString(), referralUser.role.toString());
            await FireStoreUtils.referralAdd(
              ReferralModel(
                  userId: FireStoreUtils.getCurrentUid(),
                  referralBy: referralUser.userId,
                  role: Constant.owner,
                  referralRole: referralUser.role,
                  referralCode: Constant.getReferralCode(firstTwoChar)),
            );

            String? referrerEmail;
            String? referrerName;
            if (referralUser.role == Constant.user) {
              UserModel? user = await FireStoreUtils.getCustomerUserProfile(
                  referralUser.userId.toString());
              referrerEmail = user?.email;
              referrerName = "${user?.firstName} ${user?.lastName}";
            } else if (referralUser.role == Constant.owner) {
              OwnerModel? owner = await FireStoreUtils.getOwnerProfile(
                  referralUser.userId.toString());
              referrerEmail = owner?.email;
              referrerName = "${owner?.firstName} ${owner?.lastName}";
            } else {
              DriverUserModel? driver =
                  await FireStoreUtils.getDriverUserProfile(
                      referralUser.userId.toString());
              referrerEmail = driver?.email;
              referrerName = "${driver?.firstName} ${driver?.lastName}";
            }

            if (referrerEmail != null) {
              EmailTemplateService.sendEmail(
                type: "refer_and_earn",
                referralCode: referralUser.referralCode,
                toEmail: referrerEmail,
                variables: {
                  "name": referrerName,
                  "referral_name":
                      "${ownerModel.value.firstName} ${ownerModel.value.lastName}",
                  "amount":
                      Constant.amountShow(amount: Constant.referralAmount),
                  'app_name': Constant.appName.value
                },
              );
            }
          } else {
            await FireStoreUtils.referralAdd(
              ReferralModel(
                  userId: FireStoreUtils.getCurrentUid(),
                  referralBy: "",
                  role: Constant.owner,
                  referralRole: "",
                  referralCode: Constant.getReferralCode(firstTwoChar)),
            );
          }
        } else {
          ShowToastDialog.closeLoader();
          ShowToastDialog.toast("Invalid Referral Code".tr);
        }
      } else {
        await FireStoreUtils.referralAdd(ReferralModel(
          userId: FireStoreUtils.getCurrentUid(),
          referralBy: "",
          role: Constant.owner,
          referralRole: "",
          referralCode: Constant.getReferralCode(firstTwoChar),
        ));
      }

      bool? updateResult = await FireStoreUtils.updateOwner(ownerModel.value);
      ShowToastDialog.closeLoader();

      if (updateResult == true) {
        Constant.isLogin = await FireStoreUtils.isLogin();
        Constant.ownerModel = await FireStoreUtils.getOwnerProfile(
            FireStoreUtils.getCurrentUid()!);
        Get.offAll(() => AccountCreatedView());
        EmailTemplateService.sendEmail(
          type: "signup",
          toEmail: ownerModel.value.email.toString(),
          variables: {
            "name":
                "${ownerModel.value.firstName} ${ownerModel.value.lastName}",
            "app_name": Constant.appName.value
          },
        );
      } else {
        ShowToastDialog.toast("Failed to update user data.".tr);
      }
    } on FirebaseAuthException catch (e) {
      ShowToastDialog.closeLoader();

      // 🔍 Firebase-specific errors
      switch (e.code) {
        case 'email-already-in-use':
          ShowToastDialog.toast("This email is already in use.".tr);
          break;
        case 'invalid-email':
          ShowToastDialog.toast("The email address is invalid.".tr);
          break;
        case 'operation-not-allowed':
          ShowToastDialog.toast("Email/password accounts are not enabled.".tr);
          break;
        case 'weak-password':
          ShowToastDialog.toast("The password is too weak.".tr);
          break;
        default:
          ShowToastDialog.toast("Signup failed: ${e.message}");
      }
    } catch (e, stack) {
      developer.log(
        'Error in signUp: $e',
        error: e,
        stackTrace: stack,
      );
      ShowToastDialog.closeLoader();
    }
  }

  Future<void> addReferralAmount(String userId, String role) async {
    WalletTransactionModel walletTransaction = WalletTransactionModel(
        id: Constant.getUuid(),
        isCredit: true,
        amount: Constant.referralAmount.toString(),
        note: "Referral Amount Credited",
        paymentType: "Wallet",
        userId: userId,
        type: role,
        createdDate: Timestamp.now());

    bool? isSuccess =
        await FireStoreUtils.setWalletTransaction(walletTransaction);
    if (isSuccess == true) {
      await FireStoreUtils.updateWalletForReferral(
          userId: userId,
          amount: double.parse(Constant.referralAmount!).toString(),
          role: role);
    }
  }

  Future<void> saveData() async {
    ShowToastDialog.showLoader("Please Wait..".tr);
    try {
      String firstTwoChar =
          firstNameController.value.text.substring(0, 2).toUpperCase();
      String fcmToken = await NotificationService.getToken();

      ownerModel.value.firstName = firstNameController.value.text.trim();
      ownerModel.value.lastName = lastNameController.value.text.trim();
      ownerModel.value.slug = Constant.fullNameString(
              firstNameController.value.text, lastNameController.value.text)
          .toSlug(delimiter: "-");
      ownerModel.value.loginType = Constant.phoneLoginType;
      ownerModel.value.email = emailController.value.text.trim();
      ownerModel.value.password = passwordController.value.text.trim();
      ownerModel.value.countryCode = countryCode.value;
      ownerModel.value.phoneNumber = mobileNumberController.value.text;
      ownerModel.value.profileImage = '';
      ownerModel.value.isOpen = false;
      ownerModel.value.fcmToken = fcmToken;
      ownerModel.value.createdAt = Timestamp.now();
      ownerModel.value.active = true;
      ownerModel.value.walletAmount = "0.0";
      ownerModel.value.userType = Constant.owner;
      ownerModel.value.vendorId = "";
      ownerModel.value.isVerified =
          Constant.isDocumentVerificationEnable == false ? true : false;
      ownerModel.value.searchNameKeywords =
          Constant.generateKeywords(ownerModel.value.fullNameString());
      ownerModel.value.searchEmailKeywords =
          Constant.generateKeywords(ownerModel.value.email.toString());

      if (referralCodeController.value.text.isNotEmpty) {
        bool isReferralValid = await FireStoreUtils.checkReferralCodeValidOrNot(
            referralCodeController.value.text);
        if (isReferralValid == true) {
          final referralUser = await FireStoreUtils.getReferralUserByCode(
              referralCodeController.value.text);
          if (referralUser != null) {
            await addReferralAmount(
                referralUser.userId.toString(), referralUser.role.toString());
            await FireStoreUtils.referralAdd(ReferralModel(
              userId: FireStoreUtils.getCurrentUid(),
              referralBy: referralUser.userId,
              role: Constant.owner,
              referralRole: referralUser.role,
              referralCode: Constant.getReferralCode(firstTwoChar),
            ));

            String? referrerEmail;
            String? referrerName;
            if (referralUser.role == Constant.user) {
              UserModel? user = await FireStoreUtils.getCustomerUserProfile(
                  referralUser.userId.toString());
              referrerEmail = user?.email;
              referrerName = "${user?.firstName} ${user?.lastName}";
            } else if (referralUser.role == Constant.owner) {
              OwnerModel? owner = await FireStoreUtils.getOwnerProfile(
                  referralUser.userId.toString());
              referrerEmail = owner?.email;
              referrerName = "${owner?.firstName} ${owner?.lastName}";
            } else {
              DriverUserModel? driver =
                  await FireStoreUtils.getDriverUserProfile(
                      referralUser.userId.toString());
              referrerEmail = driver?.email;
              referrerName = "${driver?.firstName} ${driver?.lastName}";
            }

            if (referrerEmail != null) {
              EmailTemplateService.sendEmail(
                type: "refer_and_earn",
                referralCode: referralUser.referralCode,
                toEmail: referrerEmail,
                variables: {
                  "name": referrerName,
                  "referral_name":
                      "${ownerModel.value.firstName} ${ownerModel.value.lastName}",
                  "amount":
                      Constant.amountShow(amount: Constant.referralAmount),
                  'app_name': Constant.appName.value
                },
              );
            }
          } else {
            await FireStoreUtils.referralAdd(ReferralModel(
              userId: FireStoreUtils.getCurrentUid(),
              referralBy: "",
              role: Constant.owner,
              referralRole: "",
              referralCode: Constant.getReferralCode(firstTwoChar),
            ));
          }
        } else {
          ShowToastDialog.closeLoader();
          ShowToastDialog.toast("Invalid Referral Code".tr);
        }
      } else {
        ;
        await FireStoreUtils.referralAdd(ReferralModel(
          userId: FireStoreUtils.getCurrentUid(),
          referralBy: "",
          role: Constant.owner,
          referralRole: "",
          referralCode: Constant.getReferralCode(firstTwoChar),
        ));
      }

      bool value = await FireStoreUtils.addOwner(ownerModel.value);
      if (value) {
        Constant.isLogin = await FireStoreUtils.isLogin();
        Constant.ownerModel = await FireStoreUtils.getOwnerProfile(
            FireStoreUtils.getCurrentUid()!);
        EmailTemplateService.sendEmail(
          type: "signup",
          toEmail: ownerModel.value.email.toString(),
          variables: {
            "name":
                "${ownerModel.value.firstName} ${ownerModel.value.lastName}",
            "app_name": Constant.appName.value
          },
        );
        Get.offAll(() => AccountCreatedView());
      }
    } catch (e, stack) {
      developer.log(
        'Error in saveData: $e',
        error: e,
        stackTrace: stack,
      );
    } finally {
      ShowToastDialog.closeLoader();
    }
  }
}

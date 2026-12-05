// ignore_for_file: depend_on_referenced_packages

import 'dart:developer';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/employee_model.dart';
import 'package:admin_panel/app/models/role_permission_model.dart';
import 'package:admin_panel/app/routes/app_pages.dart';
import 'package:admin_panel/app/services/app_session_controller.dart';
import 'package:admin_panel/app/services/shared_preferences/app_preference.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/app/utils/notification_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginPageController extends GetxController {
  var isPasswordVisible = true.obs;
  RxString title = "Forgot Password".tr.obs;
  TextEditingController forgotPasswordEmailController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();

  RxString email = "".obs;
  RxString password = "".obs;

  @override
  void onInit() {
    getData();
    super.onInit();
  }
  Future<void> signInAdmin() async {
    ShowToastDialog.showLoader("Please wait...".tr);
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    try {
      // Admin accounts must be provisioned by the project owner in Firebase.
      // The client must never grant itself the administrator role.
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final authUser = credential.user;
      if (authUser == null) {
        await FirebaseAuth.instance.signOut();
        ShowToastDialog.closeLoader();
        return ShowToastDialog.errorToast("Authentication failed".tr);
      }

      final userDoc = await FirebaseFirestore.instance
          .collection(CollectionName.admin)
          .doc(authUser.uid)
          .get(const GetOptions(source: Source.server));
      if (!userDoc.exists) {
        await FirebaseAuth.instance.signOut();
        ShowToastDialog.closeLoader();
        return ShowToastDialog.errorToast(
          "Access denied. User record not found.".tr,
        );
      }

      final user = EmployeeModel.fromJson(userDoc.data()!)..id = userDoc.id;
      if (authUser.email != user.email) {
        user.email = authUser.email;
      }
      if (user.isActive != true) {
        await FirebaseAuth.instance.signOut();
        ShowToastDialog.closeLoader();
        return ShowToastDialog.errorToast(
          "Your account has been disabled by the administrator.".tr,
        );
      }
      final roleId = user.roleId;
      if (roleId == null || roleId.isEmpty) {
        await FirebaseAuth.instance.signOut();
        ShowToastDialog.closeLoader();
        return ShowToastDialog.errorToast(
          "Your role is not assigned. Contact administrator.".tr,
        );
      }

      final roleDoc = await FirebaseFirestore.instance
          .collection(CollectionName.rolePermissions)
          .doc(roleId)
          .get(const GetOptions(source: Source.server));
      if (!roleDoc.exists) {
        await FirebaseAuth.instance.signOut();
        ShowToastDialog.closeLoader();
        return ShowToastDialog.errorToast(
          "Administrator role is not configured.".tr,
        );
      }
      Constant.currentUserRole = RolePermissionModel.fromJson(
        roleDoc.data() as Map<String, dynamic>,
      )..id = roleDoc.id;
      Constant.employeeModel = user;
      await AppSharedPreference.setString(
        AppSharedPreference.storedRoleId,
        roleId,
      );

      // Notifications are optional for sign-in; a missing browser permission
      // or messaging token must not prevent the administrator from logging in.
      try {
        final fcmToken = await NotificationService.getToken();
        if (fcmToken != null && fcmToken.isNotEmpty) {
          await FirebaseFirestore.instance
              .collection(CollectionName.admin)
              .doc(authUser.uid)
              .update({'fcmToken': fcmToken});
          user.fcmToken = fcmToken;
        }
      } catch (e) {
        log("FCM token update skipped: ${e.runtimeType}");
      }

      if (Get.isRegistered<AppSessionController>()) {
        Get.find<AppSessionController>().seedEmployee(user);
      }
      ShowToastDialog.closeLoader();
      ShowToastDialog.successToast("Logged in successfully".tr);
      if (roleId == Constant.supportRoleId) {
        Get.offAllNamed(Routes.SUPPORT_USER_DASHBOARD);
      } else {
        Get.offAllNamed(Routes.DASHBOARD_SCREEN);
      }
    } on FirebaseAuthException catch (e) {
      ShowToastDialog.closeLoader();
      if (e.code == 'invalid-credential' || e.code == 'wrong-password') {
        ShowToastDialog.errorToast("Invalid email or password. Please try again.".tr);
      } else if (e.code == 'user-not-found') {
        ShowToastDialog.errorToast("No user found with this email.".tr);
      } else if (e.code == 'user-disabled') {
        ShowToastDialog.errorToast("This account has been disabled.".tr);
      } else if (e.code == 'too-many-requests') {
        ShowToastDialog.errorToast("Too many attempts. Please try again later.".tr);
      } else {
        ShowToastDialog.errorToast(e.message ?? "Authentication failed".tr);
      }
    } on FirebaseException catch (e) {
      await FirebaseAuth.instance.signOut();
      ShowToastDialog.closeLoader();
      log("Firestore login check failed: ${e.code}");
      ShowToastDialog.errorToast(
        "Could not verify administrator access. Check Firestore security rules.".tr,
      );
    } catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.errorToast("Login failed. Try again.".tr);
    }
  }
  Future<void> forgotPassword() async {
    String email = forgotPasswordEmailController.text.trim();
    if (email.isEmpty) {
      ShowToastDialog.errorToast("Please enter email".tr);
      return;
    }
    try {
      if (Constant.isDemo) {
        DialogBox.demoDialogBox();
        return;
      }
      ShowToastDialog.showLoader("Sending password reset email...".tr);
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      Get.back();
      ShowToastDialog.closeLoader();
      ShowToastDialog.successToast("Password reset link sent to your email".tr);
    } on FirebaseAuthException catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.errorToast(e.message ?? "Something went wrong".tr);
    } catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.errorToast("An unexpected error occurred. Please try again.".tr);
    }
  }

  Future<void> getData() async {
    await Constant.getCurrencyData();
    await Constant.getLanguageData();
  }
}

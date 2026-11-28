import 'dart:developer' as developer;

import 'package:customer/constant/show_toast_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgotPasswordController extends GetxController {
  GlobalKey<FormState> forgotPasswordFormKey = GlobalKey<FormState>();

  Rx<TextEditingController> resetEmailController = TextEditingController().obs;

  Future<void> resetPassword(String email) async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      ShowToastDialog.showToast("Password reset email sent.".tr);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        developer.log("No user found for that email.");
      } else {
        developer.log("Something went wrong.");
      }
    } catch (e) {
      developer.log("Error in resetPassword: $e");
    }
  }
}

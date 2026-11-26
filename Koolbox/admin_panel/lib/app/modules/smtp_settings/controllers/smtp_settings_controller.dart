import 'dart:developer' as developer;

import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/smtp_setting_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SmtpSettingsController extends GetxController {
  RxBool isLoading = false.obs;
  RxBool isSendingTestMail = false.obs;

  RxString title = "SMTP Settings".tr.obs;

  Rx<SMTPSettingModel> smtpSettingModel = SMTPSettingModel().obs;

  Rx<TextEditingController> smtpHostController = TextEditingController().obs;
  Rx<TextEditingController> smtpPortController = TextEditingController().obs;
  Rx<TextEditingController> userNameController = TextEditingController().obs;
  Rx<TextEditingController> passwordController = TextEditingController().obs;

  Rx<TextEditingController> testRecipientController = TextEditingController().obs;

  List<String> encryptionType = ['SSL', 'TLS'];
  RxString selectedEncryptionType = "SSL".obs;

  @override
  void onInit() {
    isLoading.value = true;
    getData();
    isLoading.value = false;
    super.onInit();
  }

  Future<void> getData() async {
    await FireStoreUtils.getSMTPSettings().then((value) {
      if (value != null) {
        smtpSettingModel.value = value;
        smtpHostController.value.text = smtpSettingModel.value.smtpHost!;
        smtpPortController.value.text = smtpSettingModel.value.smtpPort!;
        userNameController.value.text = smtpSettingModel.value.username!;
        passwordController.value.text = smtpSettingModel.value.password!;
        selectedEncryptionType.value = smtpSettingModel.value.encryption!;
      }
    });
  }

  Future<void> sendTestMail() async {
    if (Constant.isDemo) {
      ShowToastDialog.errorToast("Test mail is disabled in demo mode.".tr);
      return;
    }

    if (selectedEncryptionType.value.isEmpty) {
      ShowToastDialog.errorToast("Please Select Encryption Type.".tr);
      return;
    }
    if (smtpHostController.value.text.trim().isEmpty) {
      ShowToastDialog.errorToast("Please Add SMTP Host.".tr);
      return;
    }
    if (smtpPortController.value.text.trim().isEmpty) {
      ShowToastDialog.errorToast("Please Add SMTP Port.".tr);
      return;
    }
    if (userNameController.value.text.trim().isEmpty) {
      ShowToastDialog.errorToast("Please Add User Name.".tr);
      return;
    }
    if (passwordController.value.text.isEmpty) {
      ShowToastDialog.errorToast("Please Add Password.".tr);
      return;
    }

    final String recipient = testRecipientController.value.text.trim().isEmpty ? userNameController.value.text.trim() : testRecipientController.value.text.trim();
    if (!_isValidEmail(recipient)) {
      ShowToastDialog.errorToast("Please enter a valid recipient email.".tr);
      return;
    }

    final int? port = int.tryParse(smtpPortController.value.text.trim());
    if (port == null || port <= 0) {
      ShowToastDialog.errorToast("SMTP Port must be a number (e.g. 465 or 587).".tr);
      return;
    }

    isSendingTestMail.value = true;
    Constant.waitingLoader();
    try {
      final HttpsCallable callable = FirebaseFunctions.instance.httpsCallable(
        'sendSmtpTestEmail',
        options: HttpsCallableOptions(timeout: const Duration(seconds: 30)),
      );
      final HttpsCallableResult result = await callable.call(<String, dynamic>{
        'host': smtpHostController.value.text.trim(),
        'port': port,
        'encryption': selectedEncryptionType.value,
        'username': userNameController.value.text.trim(),
        'password': passwordController.value.text,
        'to': recipient,
      });

      final dynamic data = result.data;
      final bool ok = data is Map && data['success'] == true;
      if (ok) {
        ShowToastDialog.successToast(
          "${'Test mail sent to'.tr} $recipient. ${'Check the inbox.'.tr}",
        );
      } else {
        ShowToastDialog.errorToast("Test mail failed. Please re-check your credentials.".tr);
      }
    } on FirebaseFunctionsException catch (e) {
      // Surface the precise SMTP server error so the admin knows whether
      // it's a wrong password, a blocked port, unverified sender, etc.
      developer.log("SMTP test failed: ${e.code} ${e.message}");
      ShowToastDialog.errorToast(
        (e.message == null || e.message!.isEmpty) ? "Test mail failed (${e.code}).".tr : "Test mail failed: ${e.message}",
      );
    } catch (e, stack) {
      developer.log("Unexpected error sending test mail", error: e, stackTrace: stack);
      ShowToastDialog.errorToast("Test mail failed. Please try again.".tr);
    } finally {
      isSendingTestMail.value = false;
      if (Get.isDialogOpen ?? false) Get.back();
    }
  }

  bool _isValidEmail(String value) {
    // Pragmatic email check — catches typos like "user@" or "user@gmail"
    // without rejecting valid addresses.
    final regex = RegExp(r'^[\w\.\-+]+@[\w\-]+(\.[\w\-]+)+$');
    return regex.hasMatch(value);
  }

  Future<void> saveData() async {
    if (selectedEncryptionType.isEmpty) {
      ShowToastDialog.errorToast("Please Select Encryption Type.".tr);
      return;
    } else if (smtpHostController.value.text.isEmpty) {
      ShowToastDialog.errorToast("Please Add SMTP Host.".tr);
      return;
    } else if (smtpPortController.value.text.isEmpty) {
      ShowToastDialog.errorToast("Please Add SMTP Port.".tr);
      return;
    } else if (userNameController.value.text.isEmpty) {
      ShowToastDialog.errorToast("Please Add User Name.".tr);
      return;
    } else if (passwordController.value.text.isEmpty) {
      ShowToastDialog.errorToast("Please Add Password.".tr);
      return;
    }
    try {
      Constant.waitingLoader();
      smtpSettingModel.value.smtpHost = smtpHostController.value.text;
      smtpSettingModel.value.smtpPort = smtpPortController.value.text;
      smtpSettingModel.value.username = userNameController.value.text;
      smtpSettingModel.value.password = passwordController.value.text;
      smtpSettingModel.value.encryption = selectedEncryptionType.value;

      await FireStoreUtils.setSMTPSettings(smtpSettingModel.value);
      ShowToastDialog.successToast("Information Saved".tr);
    } catch (e) {
      ShowToastDialog.errorToast("Something went wrong".tr);
    } finally {
      Get.back();
    }
  }
}

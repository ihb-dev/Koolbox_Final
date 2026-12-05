import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Payment gateway setup is intentionally unavailable in the client.
/// Credentials must be placed in a server-side secret store only after the
/// business selects a provider and the backend verifies payments.
class PaymentController extends GetxController {
  final RxBool isLoading = false.obs;

  Future<void> getPaymentData() async {
    // Do not read settings/payment: it contains provider credentials.
    isLoading.value = false;
  }

  Future<void> savePayment() async {
    ShowToastDialog.errorToast(
      "Online payments are disabled until a provider is approved and integrated on the server.".tr,
    );
  }
}

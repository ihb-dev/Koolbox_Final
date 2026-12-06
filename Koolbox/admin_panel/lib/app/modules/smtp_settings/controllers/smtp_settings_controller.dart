import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:get/get.dart';

/// SMTP configuration is managed outside the client application. Credentials
/// must never be displayed, accepted, or sent from the Admin Panel browser.
class SmtpSettingsController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxBool isSendingTestMail = false.obs;
  final RxString title = "SMTP Settings".tr.obs;

  Future<void> getData() async {}

  Future<void> saveData() async {
    ShowToastDialog.errorToast(
      "Email delivery credentials are server-managed and cannot be saved from this browser.".tr,
    );
  }

  Future<void> sendTestMail() async {
    ShowToastDialog.errorToast(
      "Email delivery credentials are server-managed and cannot be tested from this browser.".tr,
    );
  }
}

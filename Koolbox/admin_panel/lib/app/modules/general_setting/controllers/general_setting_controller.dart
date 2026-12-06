import 'package:get/get.dart';

/// Push messages are delivered by Cloud Functions. Service-account JSON and
/// FCM server credentials must never be uploaded or edited in this client.
class GeneralSettingController extends GetxController {
  final RxString title = "Notification Settings".tr.obs;
  final RxBool isLoading = false.obs;

  Future<void> getSettingData() async {
    // No client-side service credential settings are available by design.
  }
}

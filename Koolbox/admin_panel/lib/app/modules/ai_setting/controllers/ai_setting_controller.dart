import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/aI_setting_model.dart';
import 'package:get/get.dart';

/// AI provider configuration is server-owned; never load API keys into the UI.
class AiSettingController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxString title = "AI Settings".tr.obs;
  final Rx<AISettingModel> aiSettingModel = AISettingModel(active: false).obs;

  Future<void> getData() async {
    isLoading.value = false;
    aiSettingModel.value = AISettingModel(active: false);
  }

  Future<void> saveData() async {
    ShowToastDialog.errorToast(
      "AI generation is unavailable until a trusted server integration is configured.".tr,
    );
  }
}

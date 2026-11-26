import 'package:get/get.dart';

import '../controllers/batching_setting_controller.dart';

class BatchingSettingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BatchingSettingController>(
      () => BatchingSettingController(),
    );
  }
}

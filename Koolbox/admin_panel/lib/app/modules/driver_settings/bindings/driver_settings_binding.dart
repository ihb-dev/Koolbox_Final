import 'package:get/get.dart';

import '../controllers/driver_settings_controller.dart';

class DriverSettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DriverSettingsController>(
      () => DriverSettingsController(),
    );
  }
}

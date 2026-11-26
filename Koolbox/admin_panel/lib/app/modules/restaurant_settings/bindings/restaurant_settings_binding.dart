import 'package:get/get.dart';

import '../controllers/restaurant_settings_controller.dart';

class RestaurantSettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RestaurantSettingsController>(
      () => RestaurantSettingsController(),
    );
  }
}

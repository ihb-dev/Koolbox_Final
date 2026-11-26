import 'package:admin_panel/app/modules/restaurant_details/controllers/restaurant_details_controller.dart';
import 'package:get/get.dart';

class RestaurantDetailsBinding extends Bindings {
  @override
  void dependencies() {
    // Force a fresh controller per navigation. The screen keys off a
    // `vendorId` route parameter — reusing a cached instance would
    // skip `onInit` and leave the previous restaurant's data visible
    // until the new fetch finished. See:
    //   delivery_boy_details_binding.dart for the same fix.
    if (Get.isRegistered<RestaurantDetailsController>()) {
      Get.delete<RestaurantDetailsController>(force: true);
    }
    Get.lazyPut<RestaurantDetailsController>(() => RestaurantDetailsController());
  }
}

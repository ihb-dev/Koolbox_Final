import 'package:admin_panel/app/modules/delivery_boy_details/controllers/delivery_boy_details_controller.dart';
import 'package:get/get.dart';

class DeliveryBoyDetailsBinding extends Bindings {
  @override
  void dependencies() {
    // The detail screen keys off the `driverId` route parameter. If
    // GetX has cached an instance from a previous navigation, reusing
    // it would skip `onInit` and leave the previous driver's data on
    // screen until the new fetch finished — and sometimes it never
    // refetches at all because the cached instance still thinks it's
    // already loaded. Force-delete the cached instance so every
    // navigation gets a fresh controller and a clean `onInit` run.
    if (Get.isRegistered<DeliveryBoyDetailsController>()) {
      Get.delete<DeliveryBoyDetailsController>(force: true);
    }
    Get.lazyPut<DeliveryBoyDetailsController>(() => DeliveryBoyDetailsController());
  }
}

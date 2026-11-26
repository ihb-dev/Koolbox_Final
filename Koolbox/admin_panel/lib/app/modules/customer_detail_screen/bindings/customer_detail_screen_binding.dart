import 'package:admin_panel/app/modules/customer_detail_screen/controllers/customer_detail_screen_controller.dart';
import 'package:get/get.dart';

class CustomerDetailScreenBinding extends Bindings {
  @override
  void dependencies() {
    // Force a fresh controller per navigation. The screen keys off the
    // `userId` route parameter — reusing a cached instance would skip
    // `onInit` and leave the previous customer's profile / orders
    // visible until the new fetch finished. See:
    //   delivery_boy_details_binding.dart for the same fix.
    if (Get.isRegistered<CustomerDetailScreenController>()) {
      Get.delete<CustomerDetailScreenController>(force: true);
    }
    Get.lazyPut<CustomerDetailScreenController>(
      () => CustomerDetailScreenController(),
    );
  }
}

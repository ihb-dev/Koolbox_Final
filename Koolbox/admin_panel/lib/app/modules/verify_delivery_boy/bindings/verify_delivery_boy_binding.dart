import 'package:admin_panel/app/modules/verify_delivery_boy/controllers/verify_delivery_boy_controller.dart';
import 'package:get/get.dart';


class VerifyDeliveryBoyBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<VerifyDeliveryBoyController>(
      () => VerifyDeliveryBoyController(),
    );
  }
}

import 'package:get/get.dart';

import '../controllers/owner_detail_controller.dart';

class OwnerDetailBinding extends Bindings {
  @override
  void dependencies() {
    // Force a fresh controller per navigation. The screen keys off the
    // `ownerId` route parameter — reusing a cached instance would skip
    // `onInit` and leave the previous owner's profile / wallet / KPI
    // tiles visible until the new fetch finished. See:
    //   delivery_boy_details_binding.dart for the same fix.
    if (Get.isRegistered<OwnerDetailController>()) {
      Get.delete<OwnerDetailController>(force: true);
    }
    Get.lazyPut<OwnerDetailController>(
      () => OwnerDetailController(),
    );
  }
}

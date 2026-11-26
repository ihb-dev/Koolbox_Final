import 'package:get/get.dart';

import '../controllers/your_subscription_controller.dart';

class YourSubscriptionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<YourSubscriptionController>(
      () => YourSubscriptionController(),
    );
  }
}

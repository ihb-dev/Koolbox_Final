import 'package:get/get.dart';

import '../controllers/subscription_plans_controller.dart';

class SubscriptionPlansBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SubscriptionPlansController>(
      () => SubscriptionPlansController(),
    );
  }
}

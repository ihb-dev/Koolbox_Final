import 'package:get/get.dart';

import '../controllers/my_rewards_controller.dart';

class MyRewardsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MyRewardsController>(() => MyRewardsController());
  }
}

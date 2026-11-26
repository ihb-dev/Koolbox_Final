import 'package:get/get.dart';

import '../controllers/reward_setting_controller.dart';

class RewardSettingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RewardSettingController>(
      () => RewardSettingController(),
    );
  }
}

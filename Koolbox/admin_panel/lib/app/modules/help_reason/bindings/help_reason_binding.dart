import 'package:get/get.dart';

import '../controllers/help_reason_controller.dart';

class HelpReasonBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HelpReasonController>(
      () => HelpReasonController(),
    );
  }
}

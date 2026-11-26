import 'package:get/get.dart';

import '../controllers/support_user_dashboard_controller.dart';

class SupportUserDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SupportUserDashboardController>(
      () => SupportUserDashboardController(),
    );
  }
}

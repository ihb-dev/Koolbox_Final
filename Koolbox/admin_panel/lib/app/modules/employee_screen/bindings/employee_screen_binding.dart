import 'package:get/get.dart';

import '../controllers/employee_screen_controller.dart';

class EmployeeScreenBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EmployeeScreenController>(
      () => EmployeeScreenController(),
    );
  }
}

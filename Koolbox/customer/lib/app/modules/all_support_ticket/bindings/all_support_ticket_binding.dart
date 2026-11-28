import 'package:get/get.dart';

import '../controllers/all_support_ticket_controller.dart';

class AllSupportTicketBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AllSupportTicketController>(
      () => AllSupportTicketController(),
    );
  }
}

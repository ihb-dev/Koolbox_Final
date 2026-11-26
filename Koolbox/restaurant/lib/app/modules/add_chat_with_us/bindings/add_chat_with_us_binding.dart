import 'package:get/get.dart';

import '../controllers/add_chat_with_us_controller.dart';

class AddChatWithUsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AddChatWithUsController>(
      () => AddChatWithUsController(),
    );
  }
}

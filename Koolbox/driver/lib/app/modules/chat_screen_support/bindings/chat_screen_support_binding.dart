import 'package:get/get.dart';

import '../controllers/chat_screen_support_controller.dart';

class ChatScreenSupportBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ChatScreenSupportController>(
      () => ChatScreenSupportController(),
    );
  }
}

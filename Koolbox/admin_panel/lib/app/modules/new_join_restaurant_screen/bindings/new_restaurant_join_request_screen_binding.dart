import 'package:admin_panel/app/modules/new_join_restaurant_screen/controllers/new_restaurant_join_request_controller.dart';
import 'package:get/get.dart';


class NewRestaurantJoinRequestBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NewRestaurantJoinRequestController>(
      () => NewRestaurantJoinRequestController(),
    );
  }
}

import 'package:get/get.dart';

import '../controllers/popular_restaurant_controller.dart';

class PopularRestaurantBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PopularRestaurantController>(
      () => PopularRestaurantController(),
    );
  }
}

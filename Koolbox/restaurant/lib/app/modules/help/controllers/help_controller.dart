import 'dart:developer';
import 'package:get/get.dart';
import 'package:restaurant/app/models/order_model.dart';
import 'package:restaurant/utils/fire_store_utils.dart';

class HelpController extends GetxController {
  RxBool isLoading = true.obs;
  Rx<OrderModel> orderModel = OrderModel().obs;

  @override
  void onInit() {
    super.onInit();
    getLastCompletedOrder();
  }

  Future<void> getLastCompletedOrder() async {
    try {
      final result = await FireStoreUtils.getLastCompletedOrder();
      if (result != null && result.isNotEmpty) {
        orderModel.value = result.first;
        log("Last completed order: ${orderModel.value.toJson()}");
      } else {
        orderModel.value = OrderModel();
      }
    } catch (e) {
      log("Error: $e");
      orderModel.value = OrderModel();
    }

    isLoading.value = false;
  }
}

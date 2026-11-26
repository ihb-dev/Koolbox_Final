import 'dart:developer' as developer;

import 'package:driver/app/models/customer_user_model.dart';
import 'package:driver/app/models/driver_user_model.dart';
import 'package:driver/app/models/order_model.dart';
import 'package:driver/app/models/owner_model.dart';
import 'package:get/get.dart';

class OrderVerifyOtpController extends GetxController {
  Rx<OrderModel> orderModel = OrderModel().obs;
  Rx<DriverUserModel> driverUserModel = DriverUserModel().obs;
  Rx<OwnerModel> ownerModel = OwnerModel().obs;
  Rx<CustomerUserModel> customerModel = CustomerUserModel().obs;
  RxString enteredOtp = "".obs;
  RxBool isLoading = true.obs;

  @override
  Future<void> onInit() async {
    await getArguments();
    super.onInit();
  }

  Future<void> getArguments() async {
    try {
      final argumentData = Get.arguments;
      developer.log("Received arguments: $argumentData");
      if (argumentData != null) {
        orderModel.value = argumentData["orderModel"];
        driverUserModel.value = argumentData["driverUserModel"];
        customerModel.value = argumentData["customerModel"];
        ownerModel.value = argumentData["ownerModel"];
        developer.log("OrderModel ID: ${orderModel.value.id}");
        developer.log("DriverUserModel ID: ${driverUserModel.value.driverId}");
        developer.log("OwnerModel : ${ownerModel.value.id}");
        developer.log("CustomerModel : ${customerModel.value.id}");
      } else {
        developer.log("Arguments are NULL ❌");
      }
    } catch (e, stack) {
      developer.log("Error getting arguments", error: e, stackTrace: stack);
    } finally {
      isLoading.value = false;
    }
  }

}

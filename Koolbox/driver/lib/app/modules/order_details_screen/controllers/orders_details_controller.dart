// ignore_for_file: unnecessary_overrides

import 'dart:developer' as developer;

import 'package:driver/app/models/customer_user_model.dart';
import 'package:driver/app/models/order_model.dart';
import 'package:driver/app/models/reject_driver_reason_model.dart';
import 'package:driver/app/models/review_customer_model.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/utils/fire_store_utils.dart';
import 'package:get/get.dart';

class OrderDetailsScreenController extends GetxController {
  RxBool isRejected = true.obs;
  RxBool isLoading = true.obs;

  Rx<OrderModel> orderModel = OrderModel().obs;
  Rx<CustomerUserModel> customerUSerModel = CustomerUserModel().obs;
  Rx<ReviewModel> reviewModel = ReviewModel().obs;

  RxString userRejectedReasons = ''.obs;

  @override
  void onInit() {
    getArgument();
    super.onInit();
  }

  Future<void> getArgument() async {
    try {
      isLoading.value = true;
      dynamic argumentData = Get.arguments;

      if (argumentData != null) {
        customerUSerModel.value = await argumentData['CustomerUserModel'];
        orderModel.value = await argumentData['OrderModel'];
        isRejected.value = await argumentData['isRejected'];
        getTotalTax();
        await getReview();
      }

      if (isRejected.value == true) {
        final rejectedReasons = orderModel.value.rejectedDriverReason ?? [];

        final matchingReason = rejectedReasons.firstWhere(
          (reason) => reason.driverId == FireStoreUtils.getCurrentUid(),
          orElse: () =>
              RejectDriverReasonModel(reason: 'No reason found', driverId: ''),
        );

        userRejectedReasons.value = matchingReason.reason ?? 'No reason found';
      }
    } catch (e, stack) {
      developer.log("Error in getArgument", error: e, stackTrace: stack);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getReview() async {
    try {
      final value =
          await FireStoreUtils.getReview(orderModel.value.id.toString());
      if (value != null) {
        reviewModel.value = value;
      }
    } catch (e, stack) {
      developer.log("Error in getReview", error: e, stackTrace: stack);
    }
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  RxDouble restaurantTaxAmount = 0.0.obs;
  RxDouble packagingTaxAmount = 0.0.obs;
  RxDouble deliveryTaxAmount = 0.0.obs;

  double getTotalTax() {
    // Reset so repeated calls don't double-count.
    restaurantTaxAmount.value = 0.0;
    packagingTaxAmount.value = 0.0;
    deliveryTaxAmount.value = 0.0;

    // Product tax — legacy product_wise orders have taxList = null but still
    // carry per-item taxes on each cart item. Recover so the "Tax & Other"
    // summary matches what the customer actually paid.
    final orderTaxList = orderModel.value.taxList;
    if (orderTaxList != null && orderTaxList.isNotEmpty) {
      for (var element in orderTaxList) {
        restaurantTaxAmount.value += Constant.calculateTax(
          amount: ((double.parse(orderModel.value.subTotal ?? '0.0')) -
                  double.parse((orderModel.value.discount ?? '0.0').toString()))
              .toString(),
          taxModel: element,
        );
      }
    } else {
      for (final item in (orderModel.value.items ?? [])) {
        final itemTaxes = item.taxes;
        if (itemTaxes == null || itemTaxes.isEmpty) continue;
        final base = item.totalAmount ?? 0.0;
        for (final t in itemTaxes) {
          if (t.active != true) continue;
          final rate = double.tryParse(t.value?.toString() ?? '0') ?? 0.0;
          restaurantTaxAmount.value +=
              t.isFix == true ? rate : (base * rate / 100);
        }
      }
    }

    if (Constant.isDeliveryCharge == true &&
        orderModel.value.deliveryCharge != "0.0" &&
        orderModel.value.deliveryCharge != "0") {
      for (var element in (orderModel.value.deliveryTaxList ?? [])) {
        deliveryTaxAmount.value += Constant.calculateTax(
          amount: orderModel.value.deliveryCharge.toString(),
          taxModel: element,
        );
      }
    }

    for (var element in (orderModel.value.packagingTaxList ?? [])) {
      packagingTaxAmount.value += Constant.calculateTax(
        amount: orderModel.value.packagingFee.toString(),
        taxModel: element,
      );
    }

    return restaurantTaxAmount.value +
        packagingTaxAmount.value +
        deliveryTaxAmount.value;
  }
}

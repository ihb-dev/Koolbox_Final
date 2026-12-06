import 'dart:async';
import 'dart:developer' as developer;
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:customer/app/models/order_model.dart';
import 'package:customer/app/models/driver_user_model.dart';
import 'package:customer/app/models/review_model.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/collection_name.dart';
import 'package:customer/constant/order_status.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/services/wallet_service.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:get/get.dart';

class OrderDetailScreenController extends GetxController {
  RxBool isLoading = true.obs;
  Rx<OrderModel> bookingModel = OrderModel().obs;
  Rx<ReviewModel> reviewModel = ReviewModel().obs;
  Rx<DriverUserModel> driverModel = DriverUserModel().obs;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
      _orderSubscription;

  @override
  void onInit() {
    getArguments();
    super.onInit();
  }

  Future<void> getArguments() async {
    try {
      dynamic argumentData = Get.arguments;
      if (argumentData != null) {
        bookingModel.value = argumentData["bookingModel"];
        _subscribeToOrder();
        await getDriver();
        await getReview();
        getTotalTax();
      }
    } catch (e, stack) {
      developer.log("Error getting arguments: ", error: e, stackTrace: stack);
    } finally {
      isLoading.value = false;
    }
  }

  void _subscribeToOrder() {
    final orderId = bookingModel.value.id;
    if (orderId == null || orderId.isEmpty) return;
    _orderSubscription = FirebaseFirestore.instance
        .collection(CollectionName.orders)
        .doc(orderId)
        .snapshots()
        .listen((snapshot) {
      final data = snapshot.data();
      if (data == null) return;
      bookingModel.value = OrderModel.fromJson(data);
      if (bookingModel.value.driverId != driverModel.value.driverId) {
        getDriver();
      }
    }, onError: (Object error, StackTrace stackTrace) {
      developer.log("Order detail updates unavailable",
          error: error, stackTrace: stackTrace);
    });
  }

  Future<void> confirmReceipt() async {
    final orderId = bookingModel.value.id;
    if (orderId == null || orderId.isEmpty) {
      ShowToastDialog.showToast("Order details are unavailable.".tr);
      return;
    }
    ShowToastDialog.showLoader("Please Wait..".tr);
    try {
      await WalletService().transitionOrder(
        orderId: orderId,
        action: 'customer_confirm_receipt',
        idempotencyKey: 'customer_confirm_receipt_$orderId',
      );
      bookingModel.value.customerReceiptConfirmed = true;
      if (bookingModel.value.paymentState == 'paid' ||
          bookingModel.value.paymentStatus == true) {
        bookingModel.value.customerStatus = 'completed';
        bookingModel.value.orderStatus = OrderStatus.orderComplete;
      }
      bookingModel.refresh();
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast("Receipt confirmed.".tr);
    } on FirebaseException catch (error) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(
          error.message ?? "Receipt could not be confirmed.".tr);
    } catch (error, stackTrace) {
      ShowToastDialog.closeLoader();
      developer.log("Could not confirm order receipt",
          error: error, stackTrace: stackTrace);
      ShowToastDialog.showToast("Receipt could not be confirmed.".tr);
    }
  }

  Future<void> getReview() async {
    try {
      final value = await FireStoreUtils.getRestaurantReview(
          bookingModel.value.id.toString());
      if (value != null) {
        reviewModel.value = value;
      }
    } catch (e, stack) {
      developer.log("Error getting review: ", error: e, stackTrace: stack);
    }
  }

  Future<void> getDriver() async {
    try {
      final value = await FireStoreUtils.getDriverUserProfile(
          bookingModel.value.driverId.toString());
      if (value != null) {
        driverModel.value = value;
      }
    } catch (e, stack) {
      developer.log("Error getting driver info: ", error: e, stackTrace: stack);
    }
  }

  RxDouble restaurantTaxAmount = 0.0.obs;
  RxDouble packagingTaxAmount = 0.0.obs;
  RxDouble deliveryTaxAmount = 0.0.obs;

  double getTotalTax() {
    restaurantTaxAmount.value = 0.0;
    packagingTaxAmount.value = 0.0;
    deliveryTaxAmount.value = 0.0;

    // RESTAURANT TAX
    // Product-wise orders store taxes on each item (bookingModel.items[].taxes).
    // Order-wise orders store them on bookingModel.taxList. Branch accordingly.
    if (bookingModel.value.taxMode == 'product_wise') {
      for (final item in (bookingModel.value.items ?? [])) {
        final taxes = item.taxes;
        if (taxes == null || taxes.isEmpty) continue;
        final base = item.totalAmount ?? 0.0;
        for (final t in taxes) {
          final rate = double.tryParse(t.value ?? '0') ?? 0.0;
          restaurantTaxAmount.value +=
              t.isFix == true ? rate : (base * rate / 100);
        }
      }
    } else {
      for (var element in (bookingModel.value.taxList ?? [])) {
        restaurantTaxAmount.value += Constant.calculateTax(
          amount: ((double.parse(bookingModel.value.subTotal ?? '0.0')) -
                  double.parse(
                      (bookingModel.value.discount ?? '0.0').toString()))
              .toString(),
          taxModel: element,
        );
      }
    }

    // 🔴 FIX: deliveryCharge proper parse
    double deliveryCharge =
        double.tryParse(bookingModel.value.deliveryCharge ?? "0") ?? 0;
    // DELIVERY TAX
    if (Constant.isDeliveryCharge == true && deliveryCharge > 0) {
      for (var element in (bookingModel.value.deliveryTaxList ?? [])) {
        deliveryTaxAmount.value += Constant.calculateTax(
          amount: deliveryCharge.toString(),
          taxModel: element,
        );
      }
    } else {
      deliveryTaxAmount.value = 0.0;
    }

    // PACKAGING TAX
    for (var element in (bookingModel.value.packagingTaxList ?? [])) {
      packagingTaxAmount.value += Constant.calculateTax(
        amount: bookingModel.value.packagingFee.toString(),
        taxModel: element,
      );
    }
    log("Restaurant Tax: ${restaurantTaxAmount.value}");
    log("Packaging Tax: ${packagingTaxAmount.value}");
    log("Delivery Tax: ${deliveryTaxAmount.value}");

    return restaurantTaxAmount.value +
        packagingTaxAmount.value +
        deliveryTaxAmount.value;
  }

  @override
  void onClose() {
    _orderSubscription?.cancel();
    super.onClose();
  }
}

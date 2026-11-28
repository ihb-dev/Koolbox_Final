import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:restaurant/app/models/driver_user_model.dart';
import 'package:restaurant/app/models/order_model.dart';
import 'package:restaurant/app/models/user_model.dart';
import 'package:restaurant/app/models/wallet_transaction_model.dart';
import 'package:restaurant/constant/collection_name.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant/order_status.dart';
import 'package:restaurant/constant/show_toast_dialogue.dart';
import 'package:restaurant/utils/fire_store_utils.dart';

import '../../../../constant/send_notification.dart';

class DriverOrderAssignController extends GetxController {
  RxList<DriverUserModel> driverList = <DriverUserModel>[].obs;
  RxBool isLoading = false.obs;
  var minutes = 15.obs;
  Rx<DriverUserModel> driver = DriverUserModel().obs;
  Rx<OrderModel> orderModel = OrderModel().obs;

  @override
  void onInit() {
    super.onInit();
    getArgument();
    getData();
  }

  void getArgument() {
    dynamic argument = Get.arguments;
    if (argument != null) {
      orderModel.value = argument['OrderModel'];
      minutes.value = argument['preparationTime'];
    }
  }

  Future<void> getData() async {
    try {
      isLoading.value = true;
      final value = await FireStoreUtils.getSelfDeliveryDriversByVendorId(Constant.vendorModel!.id.toString());
      if (value != null) {
        driverList.value = value;
      }
    } catch (e, stack) {
      log('Error fetching drivers:', error: e, stackTrace: stack);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> rejectOrder() async {
    try {
      ShowToastDialog.showLoader("Please Wait..".tr);

      orderModel.value.orderStatus = OrderStatus.orderRejected;
      FireStoreUtils.updateOrder(orderModel.value);
      UserModel? userModel = await FireStoreUtils.getCustomerUserProfile(orderModel.value.customerId.toString());
      Map<String, dynamic> payLoad = <String, dynamic>{
        "orderId": orderModel.value.id,
        'customerId': orderModel.value.customerId,
        'senderId': FireStoreUtils.getCurrentUid(),
        'type': 'order',
        'userType': Constant.user
      };
      await SendNotification.sendOneNotification(
          isSaveNotification: true,
          token: userModel!.fcmToken.toString(),
          title: "Order Rejected by Restaurant",
          body: 'Your Order #${orderModel.value.id.toString().substring(0, 5)} has been Rejected by Restaurant.',
          payload: payLoad,
          isNewOrder: false);
      if (orderModel.value.paymentStatus == true) {
        WalletTransactionModel userTransactionModel = WalletTransactionModel(
            id: Constant.getUuid(),
            amount: orderModel.value.totalAmount.toString(),
            createdDate: Timestamp.now(),
            paymentType: 'Wallet',
            transactionId: orderModel.value.id,
            isCredit: true,
            type: "user",
            userId: orderModel.value.customerId!.toString(),
            note: "Order Cancelled");
        final value = await FireStoreUtils.setWalletTransaction(userTransactionModel);
        if (value == true) {
          await FireStoreUtils.updateUserWallet(
            amount: "+${orderModel.value.totalAmount.toString()}",
            customerId: orderModel.value.customerId!.toString(),
          );
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print("driverOrderAssign error: $e");
      }
      ShowToastDialog.toast("Something went wrong".tr);
    } finally {
      ShowToastDialog.closeLoader();
    }
  }

  Future<void> selectedDriverOrderAssign(String orderId, String driverId) async {
    try {
      ShowToastDialog.showLoader("Please Wait..".tr);
      // Server-authoritative assignment: the assign_driver transition sets
      // order.driverId and the driver's activeOrderIds atomically on the
      // server. No client-side driver document writes.
      orderModel.value.driverId = driverId;
      orderModel.value.orderStatus = OrderStatus.driverAssigned;
      orderModel.value.assignedAt = Timestamp.now();
      orderModel.value.foodIsReadyToPickup = false;
      // orderModel.value.preparationTime = minutes.value.toString();
      computeAndSaveEtaLocalFallback(orderModel.value);
      await FireStoreUtils.updateOrder(orderModel.value);
      log("✅ Order $orderId assigned to Driver $driverId successfully");

      UserModel? userModel = await FireStoreUtils.getCustomerUserProfile(orderModel.value.customerId.toString());

      if (userModel != null && userModel.fcmToken?.isNotEmpty == true) {
        Map<String, dynamic> customerPayload = {
          "orderId": orderModel.value.id,
          'customerId': userModel.id,
          'senderId': FireStoreUtils.getCurrentUid(),
          'type': 'order',
          'userType': Constant.user
        };

        await SendNotification.sendOneNotification(
          isSaveNotification: true,
          token: userModel.fcmToken.toString(),
          title: "Order Accepted by Restaurant",
          body: 'Your Order #${orderModel.value.id.toString().substring(0, 5)} has been accepted by the restaurant.',
          payload: customerPayload,
          isNewOrder: false,
        );
      }

      DriverUserModel? driverModel = await FireStoreUtils.getDriverUserProfile(driverId);

      if (driverModel != null && driverModel.fcmToken?.isNotEmpty == true) {
        Map<String, dynamic> driverPayload = {
          "orderId": orderModel.value.id,
          'driverId': driverModel.driverId,
          'senderId': FireStoreUtils.getCurrentUid(),
          'type': 'order',
          'userType': Constant.driver
        };

        await SendNotification.sendOneNotification(
          isSaveNotification: true,
          token: driverModel.fcmToken.toString(),
          title: "New Order Assigned",
          body: "You have been assigned Order #${orderModel.value.id.toString().substring(0, 5)}",
          payload: driverPayload,
          isNewOrder: true,
        );
      }

      Get.back();
    } catch (e, stack) {
      log("❌ Error assigning order to driver: $e", error: e, stackTrace: stack);
    } finally {
      ShowToastDialog.closeLoader();
    }
  }

  Future<void> computeAndSaveEtaLocalFallback(OrderModel order, {double avgKmph = 30.0}) async {
    try {
      if (order.id == null) return;

      // 1) PREP MINUTES = MAX item prep time
      int prepMinutes = 0;
      if (order.items != null && order.items!.isNotEmpty) {
        for (final item in order.items!) {
          final p = Constant.parsePreparationTime(item.preparationTime);
          if (p > prepMinutes) prepMinutes = p;
        }
      }
      if (prepMinutes == 0) prepMinutes = 10;

      // 2) VENDOR & CUSTOMER
      final vendorLoc = order.vendorAddress?.location;
      final customerLoc = order.customerAddress?.location;
      if (vendorLoc == null || vendorLoc.latitude == null || vendorLoc.longitude == null) {
        if (kDebugMode) {
          print('computeAndSaveEtaLocalFallback: vendor location missing, skipping ETA write for order ${order.id}');
        }
        return;
      }
      final vendorLat = vendorLoc.latitude!.toDouble();
      final vendorLng = vendorLoc.longitude!.toDouble();

      int vendorToCustomerMin = 0;
      if (customerLoc != null && customerLoc.latitude != null && customerLoc.longitude != null) {
        final km = Constant.haversineDistanceKm(
          vendorLat,
          vendorLng,
          customerLoc.latitude!.toDouble(),
          customerLoc.longitude!.toDouble(),
        );
        vendorToCustomerMin = Constant.estimateMinutesByDistanceKm(km, avgKmph: avgKmph);
      }

      // 3) DRIVER -> VENDOR (only if driver already assigned)
      int driverToVendorMin = 0;
      if (order.driverId != null && order.driverId!.isNotEmpty) {
        final drvDoc = await FirebaseFirestore.instance.collection(CollectionName.driver).doc(order.driverId).get();
        if (drvDoc.exists && drvDoc.data() != null) {
          final driver = DriverUserModel.fromJson(drvDoc.data()!);
          if (driver.location != null && driver.location!.latitude != null && driver.location!.longitude != null) {
            final km = Constant.haversineDistanceKm(
              driver.location!.latitude!.toDouble(),
              driver.location!.longitude!.toDouble(),
              vendorLat,
              vendorLng,
            );
            driverToVendorMin = Constant.estimateMinutesByDistanceKm(km, avgKmph: avgKmph);
          } else {
            if (kDebugMode) {
              print('computeAndSaveEtaLocalFallback: driver ${order.driverId} has no location yet');
            }
          }
        }
      }

      order.estimatedDeliveryTime ??= ETAModel();

      final total = prepMinutes + driverToVendorMin + vendorToCustomerMin;
      final estimatedAt = DateTime.now().add(Duration(minutes: total));

      order.estimatedDeliveryTime!
        ..prepMinutes = prepMinutes.toString()
        ..driverToVendorMinutes = driverToVendorMin.toString()
        ..vendorToCustomerMinutes = vendorToCustomerMin.toString()
        ..totalMinutes = total.toString()
        ..estimatedDeliveryAt = Timestamp.fromDate(estimatedAt)
        ..lastUpdated = Timestamp.now();

      // ETA stays a local display estimate: server-authoritative order
      // documents are never written from the restaurant client.

      if (kDebugMode) {
        print('computeAndSaveEtaLocalFallback: local ETA for order ${order.id} -> '
            'prep=$prepMinutes, d2v=$driverToVendorMin, v2c=$vendorToCustomerMin, total=$total, eta=$estimatedAt');
      }
    } catch (e, st) {
      if (kDebugMode) {
        print('computeAndSaveEtaLocalFallback error: $e\n$st');
      }
    }
  }
}

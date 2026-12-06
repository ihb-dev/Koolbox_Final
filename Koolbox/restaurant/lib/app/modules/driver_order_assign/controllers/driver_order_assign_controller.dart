import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:restaurant/app/models/driver_user_model.dart';
import 'package:restaurant/app/models/order_model.dart';
import 'package:restaurant/constant/collection_name.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant/order_status.dart';
import 'package:restaurant/constant/show_toast_dialogue.dart';
import 'package:restaurant/utils/fire_store_utils.dart';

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
      final value = await FireStoreUtils.getSelfDeliveryDriversByVendorId(
          Constant.vendorModel!.id.toString());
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
      final orderId = orderModel.value.id;
      if (orderId == null ||
          orderId.isEmpty ||
          !await FireStoreUtils.cancelRestaurantOrder(
            orderId: orderId,
            reason: "No delivery driver was available",
          )) {
        ShowToastDialog.toast(
            "Order could not be cancelled. Refresh and try again.".tr);
        return;
      }
      Get.back();
    } catch (e) {
      if (kDebugMode) {
        print("driverOrderAssign error: $e");
      }
      ShowToastDialog.toast("Something went wrong".tr);
    } finally {
      ShowToastDialog.closeLoader();
    }
  }

  Future<void> selectedDriverOrderAssign(
      String orderId, String driverId) async {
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
      if (!await FireStoreUtils.updateOrder(orderModel.value)) {
        ShowToastDialog.toast(
            "Driver assignment failed. Refresh and try again.".tr);
        return;
      }
      log("✅ Order $orderId assigned to Driver $driverId successfully");
      Get.back();
    } catch (e, stack) {
      log("❌ Error assigning order to driver: $e", error: e, stackTrace: stack);
    } finally {
      ShowToastDialog.closeLoader();
    }
  }

  Future<void> computeAndSaveEtaLocalFallback(OrderModel order,
      {double avgKmph = 30.0}) async {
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
      if (vendorLoc == null ||
          vendorLoc.latitude == null ||
          vendorLoc.longitude == null) {
        if (kDebugMode) {
          print(
              'computeAndSaveEtaLocalFallback: vendor location missing, skipping ETA write for order ${order.id}');
        }
        return;
      }
      final vendorLat = vendorLoc.latitude!.toDouble();
      final vendorLng = vendorLoc.longitude!.toDouble();

      int vendorToCustomerMin = 0;
      if (customerLoc != null &&
          customerLoc.latitude != null &&
          customerLoc.longitude != null) {
        final km = Constant.haversineDistanceKm(
          vendorLat,
          vendorLng,
          customerLoc.latitude!.toDouble(),
          customerLoc.longitude!.toDouble(),
        );
        vendorToCustomerMin =
            Constant.estimateMinutesByDistanceKm(km, avgKmph: avgKmph);
      }

      // 3) DRIVER -> VENDOR (only if driver already assigned)
      int driverToVendorMin = 0;
      if (order.driverId != null && order.driverId!.isNotEmpty) {
        final drvDoc = await FirebaseFirestore.instance
            .collection(CollectionName.driver)
            .doc(order.driverId)
            .get();
        if (drvDoc.exists && drvDoc.data() != null) {
          final driver = DriverUserModel.fromJson(drvDoc.data()!);
          if (driver.location != null &&
              driver.location!.latitude != null &&
              driver.location!.longitude != null) {
            final km = Constant.haversineDistanceKm(
              driver.location!.latitude!.toDouble(),
              driver.location!.longitude!.toDouble(),
              vendorLat,
              vendorLng,
            );
            driverToVendorMin =
                Constant.estimateMinutesByDistanceKm(km, avgKmph: avgKmph);
          } else {
            if (kDebugMode) {
              print(
                  'computeAndSaveEtaLocalFallback: driver ${order.driverId} has no location yet');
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
        print(
            'computeAndSaveEtaLocalFallback: local ETA for order ${order.id} -> '
            'prep=$prepMinutes, d2v=$driverToVendorMin, v2c=$vendorToCustomerMin, total=$total, eta=$estimatedAt');
      }
    } catch (e, st) {
      if (kDebugMode) {
        print('computeAndSaveEtaLocalFallback error: $e\n$st');
      }
    }
  }
}

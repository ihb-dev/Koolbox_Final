// ignore_for_file: depend_on_referenced_packages

import 'dart:async';
import 'dart:developer' as developer;
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:restaurant/app/models/batching_setting_model.dart';
import 'package:restaurant/app/models/driver_user_model.dart';
import 'package:restaurant/app/models/order_model.dart';
import 'package:restaurant/app/models/wallet_transaction_model.dart';
import 'package:restaurant/constant/collection_name.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant/order_status.dart';
import 'package:restaurant/utils/fire_store_utils.dart';
import '../../../../constant/show_toast_dialogue.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;

class HomeController extends GetxController with GetTickerProviderStateMixin {
  RxBool isLoading = false.obs;
  RxBool restaurantStatus = false.obs;
  var minutes = 15.obs;
  RxString selectedTags = "Preparing".obs;

  late TabController tabController;
  RxList<OrderModel> newOrderList = <OrderModel>[].obs;
  RxList<OrderModel> preparingOrderList = <OrderModel>[].obs;
  Rx<OrderModel> orderModel = OrderModel().obs;

  RxList<OrderModel> readyOrderList = <OrderModel>[].obs;
  RxList<OrderModel> pickUpOrderList = <OrderModel>[].obs;
  RxList<OrderModel> filterOrderList = <OrderModel>[].obs;

  StreamSubscription? _newOrderSub;
  StreamSubscription? _prepareOrderSub;

  @override
  void onInit() {
    getData();
    tabController = TabController(length: 2, vsync: this);
    super.onInit();
  }

  int getOrderPrepMinutes(OrderModel order) {
    int maxP = 0;

    if (order.items != null && order.items!.isNotEmpty) {
      for (final item in order.items!) {
        final p = Constant.parsePreparationTime(item.preparationTime);
        if (p > maxP) maxP = p;
      }
    }

    // sensible default
    if (maxP == 0) maxP = 10;

    return maxP;
  }

  Future<void> getData() async {
    isLoading.value = true;
    try {
      getNewOrder();
      getInPrepareOrder();

      restaurantStatus.value = Constant.vendorModel?.isOnline ?? false;
    } catch (e, stack) {
      developer.log(
        'Error getting data: ',
        error: e,
        stackTrace: stack,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> isOnlineRestaurant() async {
    try {
      Constant.ownerModel?.isOpen = restaurantStatus.value;
      await FireStoreUtils.updateOwner(Constant.ownerModel!);

      Constant.vendorModel?.isOnline = restaurantStatus.value;
      await FireStoreUtils.updateRestaurant(Constant.vendorModel!);
    } catch (e, stack) {
      developer.log(
        'Error updating online status: ',
        error: e,
        stackTrace: stack,
      );
      ShowToastDialog.toast("Failed to update online status.".tr);
    }
  }

  Future<void> updateOrder(OrderModel bookingOrder) async {
    try {
      await FireStoreUtils.updateOrder(bookingOrder);
    } catch (e, stack) {
      developer.log(
        'Error updating order: ',
        error: e,
        stackTrace: stack,
      );
    }
  }

  void getNewOrder() {
    isLoading.value = true;
    try {
      _newOrderSub?.cancel();

      _newOrderSub = FireStoreUtils.fireStore
          .collection(CollectionName.orders)
          .where('vendorId', isEqualTo: Constant.ownerModel!.vendorId)
          .where('orderStatus', whereIn: [OrderStatus.orderPending, OrderStatus.lifecyclePending])
          .orderBy('createdAt', descending: true)
          .snapshots()
          .listen(
        (event) {
          newOrderList.clear();
          List<OrderModel> orderList = [];

          for (var doc in event.docs) {
            OrderModel model = OrderModel.fromJson(doc.data());
            orderList.add(model);
          }

          newOrderList.assignAll(orderList);
          isLoading.value = false;
        },
      );
    } catch (e) {
      isLoading.value = false;
      developer.log("Error in getNewOrder(): $e");
    }
  }

  void getInPrepareOrder() {
    isLoading.value = true;
    try {
      _prepareOrderSub?.cancel();

      _prepareOrderSub = FireStoreUtils.fireStore
          .collection(CollectionName.orders)
          .where('vendorId', isEqualTo: Constant.ownerModel!.vendorId)
          .where("orderStatus", whereIn: [
            OrderStatus.orderAccepted,
            OrderStatus.driverAssigned,
            OrderStatus.driverAccepted,
            OrderStatus.driverRejected,
            OrderStatus.orderOnReady,
            OrderStatus.driverPickup,
            OrderStatus.lifecyclePreparing,
            OrderStatus.lifecycleOnTheWay,
          ])
          .orderBy('createdAt', descending: true)
          .snapshots()
          .listen((event) {
            preparingOrderList.clear();
            List<OrderModel> orderList = [];

            for (var doc in event.docs) {
              OrderModel model = OrderModel.fromJson(doc.data());
              orderList.add(model);
            }

            preparingOrderList.assignAll(orderList);
            isLoading.value = false;
          });
    } catch (e) {
      isLoading.value = false;
      developer.log("Error in getInPrepareOrder(): $e");
    }
  }

  Future<void> addPaymentInWalletForRestaurant(OrderModel orderModel) async {
    try {
      double orderSubTotalAmount = double.tryParse(orderModel.subTotal ?? "0") ?? 0;

      double discountAmount = 0.0;
      double restaurantTaxAmount = 0.0;
      double packagingTaxAmount = 0.0;
      double packagingFee = double.tryParse(orderModel.packagingFee ?? "0") ?? 0;

      if (orderModel.coupon != null && orderModel.coupon!.isVendorOffer == true) {
        discountAmount = double.tryParse(orderModel.discount ?? "0") ?? 0;
      }

      if (orderModel.packagingFee != null && orderModel.packagingFee != "0.0" && orderModel.packagingFee != "0") {
        for (var taxModel in orderModel.packagingTaxList!) {
          packagingTaxAmount += double.parse(Constant.calculateTax(amount: packagingFee.toString(), taxModel: taxModel).toString());
        }
      }

      // Restaurant tax:
      //  • order_wise (legacy) — iterate order.taxList, each tax applied
      //    to the full subtotal.
      //  • product_wise — sum per-item taxes from order.items[].taxes,
      //    each tax's rate applied to that item's totalAmount.
      if (orderModel.taxMode == 'product_wise') {
        for (final item in (orderModel.items ?? [])) {
          final taxes = item.taxes;
          if (taxes == null || taxes.isEmpty) continue;
          final base = item.totalAmount ?? 0.0;
          for (final t in taxes) {
            final rate = double.tryParse(t.value ?? '0') ?? 0.0;
            restaurantTaxAmount += t.isFix == true ? rate : (base * rate / 100);
          }
        }
      } else {
        for (var taxModel in (orderModel.taxList ?? [])) {
          restaurantTaxAmount += double.parse(Constant.calculateTax(amount: orderSubTotalAmount.toString(), taxModel: taxModel).toString());
        }
      }

      double finalOwnerAmount = (orderSubTotalAmount - discountAmount) + restaurantTaxAmount + packagingFee + packagingTaxAmount;

      /// --- ADMIN COMMISSION AMOUNT ---
      bool isApplyAdminCommission = false;
      if (Constant.isSubscriptionEnable == true) {
        bool mainCommission = orderModel.adminCommissionVendor?.active ?? false;
        bool planCommission = Constant.ownerModel?.subscriptionPlan?.isAdminCommissionDeduct ?? false;

        isApplyAdminCommission = mainCommission && planCommission;

        log("_____________> Subscription : ${Constant.isSubscriptionEnable} --- Main Commission : ${orderModel.adminCommissionVendor?.active} --- Plan Commission : ${Constant.ownerModel?.subscriptionPlan?.isAdminCommissionDeduct}");
      } else {
        isApplyAdminCommission = orderModel.adminCommissionVendor?.active ?? false;
        log("--- Main Commission : ${orderModel.adminCommissionVendor?.active}");
      }

      if (isApplyAdminCommission) {
        String commissionAmount = Constant.calculateAdminCommission(
          amount: (orderSubTotalAmount - discountAmount).toStringAsFixed(2),
          adminCommission: orderModel.adminCommissionVendor,
        ).toString();

        /// --- ADMIN COMMISSION TRANSACTION ---
        WalletTransactionModel adminCommissionTransaction = WalletTransactionModel(
          id: Constant.getUuid(),
          amount: commissionAmount,
          createdDate: Timestamp.now(),
          paymentType: orderModel.paymentType,
          transactionId: orderModel.transactionPaymentId,
          userId: Constant.ownerModel!.id.toString(),
          isCredit: false,
          type: Constant.owner,
          note: "Admin Commission",
        );

        /// --- COMMISSION DEDUCTION ---
        bool? debitSuccess = await FireStoreUtils.setWalletTransaction(adminCommissionTransaction);
        if (debitSuccess!) {
          await FireStoreUtils.updateOwnerWallet(
            amount: "-$commissionAmount",
            ownerID: Constant.ownerModel!.id.toString(),
          );
        }
      }

      if (orderModel.paymentType != "Cash on Delivery") {
        WalletTransactionModel ownerTransaction = WalletTransactionModel(
          id: Constant.getUuid(),
          amount: finalOwnerAmount.toStringAsFixed(2),
          createdDate: Timestamp.now(),
          paymentType: orderModel.paymentType,
          transactionId: orderModel.transactionPaymentId,
          userId: Constant.ownerModel!.id.toString(),
          isCredit: true,
          type: Constant.owner,
          note: "Order Amount",
        );

        bool? creditSuccess = await FireStoreUtils.setWalletTransaction(ownerTransaction);
        if (creditSuccess!) {
          await FireStoreUtils.updateOwnerWallet(
            amount: finalOwnerAmount.toStringAsFixed(2),
            ownerID: Constant.ownerModel!.id.toString(),
          );
        }
      }
    } catch (e, stacktrace) {
      debugPrint("Error in addPaymentInWalletForRestaurant: $e");
      debugPrint("Stacktrace: $stacktrace");
    }
  }

  Future<bool> checkNearestDriverAvailable(double restaurantLat, double restaurantLng, {OrderModel? order}) async {
    try {
      double radiusInKm = double.tryParse(Constant.driverRadius) ?? 25;
      bool isKm = Constant.driverDistanceType.toLowerCase() == "km";
      final double effectiveRadius = isKm ? radiusInKm : radiusInKm * 0.621371;

      // 1. Check free drivers
      QuerySnapshot freeSnapshot = await FirebaseFirestore.instance.collection(CollectionName.driver).where('isOnline', isEqualTo: true).where('status', isEqualTo: 'free').get();

      if (_anyDriverWithinRadius(freeSnapshot.docs, restaurantLat, restaurantLng, effectiveRadius, isKm)) {
        return true;
      }

      // 2. Check busy drivers eligible for batching
      final batchingSnap = await FirebaseFirestore.instance.collection(CollectionName.settings).doc('batching_setting').get();
      if (!batchingSnap.exists) {
        return false;
      }
      BatchingSettingModel batchingSetting = BatchingSettingModel.fromJson(batchingSnap.data() ?? {});
      if (batchingSetting.isActive != true) {
        return false;
      }

      final int maxOrders = int.tryParse(batchingSetting.maxOrdersPerDriver.toString()) ?? 1;
      if (maxOrders < 2) return false;

      // Gate: minOrderAmountForBatching
      final double minOrderAmount = double.tryParse(batchingSetting.minOrderAmountForBatching.toString()) ?? 0;
      if (order != null && minOrderAmount > 0) {
        final double orderTotal = double.tryParse(order.totalAmount ?? '0') ?? 0;
        if (orderTotal < minOrderAmount) {
          log("Batching skipped: order total $orderTotal < min $minOrderAmount");
          return false;
        }
      }

      // Distance gates from batching settings
      final double driverToRestaurantRadius = double.tryParse(batchingSetting.driverToRestaurantRadius.toString()) ?? 0;
      final double restaurantPickupRadius = double.tryParse(batchingSetting.restaurantPickupRadius.toString()) ?? 0;
      final double customerDropDetourRadius = double.tryParse(batchingSetting.customerDropDetourRadius.toString()) ?? 0;
      final double batchCheckRadius = driverToRestaurantRadius > 0 ? driverToRestaurantRadius : effectiveRadius;

      // New order's customer location
      final double? newCustomerLat = order?.customerAddress?.location?.latitude;
      final double? newCustomerLng = order?.customerAddress?.location?.longitude;

      QuerySnapshot busySnapshot = await FirebaseFirestore.instance.collection(CollectionName.driver).where('isOnline', isEqualTo: true).where('status', isEqualTo: 'busy').get();

      for (var doc in busySnapshot.docs) {
        try {
          DriverUserModel driverUserModel = DriverUserModel.fromJson(doc.data() as Map<String, dynamic>);

          // Skip self-delivery drivers
          final vendorId = driverUserModel.vendorId;
          if (vendorId != null && vendorId.toString().isNotEmpty) continue;

          // Skip drivers at max capacity
          final activeIds = driverUserModel.activeOrderIds;
          final List<String> activeOrderIds = (activeIds is List) ? activeIds.map((e) => e.toString()).where((e) => e.isNotEmpty).toList() : <String>[];
          if (activeOrderIds.isEmpty || activeOrderIds.length >= maxOrders) continue;

          // Skip drivers with no location
          final location = driverUserModel.location;
          if (location == null || location.latitude == null || location.longitude == null) continue;

          double driverLat = (location.latitude as num).toDouble();
          double driverLng = (location.longitude as num).toDouble();

          // Gate: driverToRestaurantRadius
          double driverDistMeters = Geolocator.distanceBetween(restaurantLat, restaurantLng, driverLat, driverLng);
          double driverDist = isKm ? (driverDistMeters / 1000) : (driverDistMeters / 1609.34);
          if (driverDist > batchCheckRadius) continue;

          // Gate: check against driver's existing orders (restaurant + customer distances)
          bool gatesPassed = true;
          if (restaurantPickupRadius > 0 || (customerDropDetourRadius > 0 && newCustomerLat != null && newCustomerLng != null)) {
            final orderSnaps = await FirebaseFirestore.instance.collection(CollectionName.orders).where(FieldPath.documentId, whereIn: activeOrderIds.take(10).toList()).get();

            for (var orderDoc in orderSnaps.docs) {
              final existingOrder = orderDoc.data();

              // Gate: restaurantPickupRadius
              if (restaurantPickupRadius > 0) {
                final existingVendorLoc = existingOrder['vendorAddress']?['location'];
                if (existingVendorLoc != null && existingVendorLoc['latitude'] != null) {
                  double distMeters = Geolocator.distanceBetween(
                    restaurantLat,
                    restaurantLng,
                    (existingVendorLoc['latitude'] as num).toDouble(),
                    (existingVendorLoc['longitude'] as num).toDouble(),
                  );
                  double dist = isKm ? (distMeters / 1000) : (distMeters / 1609.34);
                  if (dist > restaurantPickupRadius) {
                    gatesPassed = false;
                    break;
                  }
                }
              }

              // Gate: customerDropDetourRadius
              if (customerDropDetourRadius > 0 && newCustomerLat != null && newCustomerLng != null) {
                final existingCustLoc = existingOrder['customerAddress']?['location'];
                if (existingCustLoc != null && existingCustLoc['latitude'] != null) {
                  double distMeters = Geolocator.distanceBetween(
                    newCustomerLat,
                    newCustomerLng,
                    (existingCustLoc['latitude'] as num).toDouble(),
                    (existingCustLoc['longitude'] as num).toDouble(),
                  );
                  double dist = isKm ? (distMeters / 1000) : (distMeters / 1609.34);
                  if (dist > customerDropDetourRadius) {
                    gatesPassed = false;
                    break;
                  }
                }
              }
            }
          }

          if (gatesPassed) {
            log("Found busy driver ${doc.id} eligible for batching (orders: ${activeOrderIds.length}/$maxOrders, dist: ${driverDist.toStringAsFixed(2)})");
            return true;
          }
        } catch (e) {
          debugPrint("Skipping busy driver ${doc.id}: $e");
        }
      }

      return false;
    } catch (e) {
      debugPrint("Error checking driver availability: $e");
      return false;
    }
  }

  bool _anyDriverWithinRadius(List<QueryDocumentSnapshot> docs, double restaurantLat, double restaurantLng, double effectiveRadius, bool isKm) {
    for (var doc in docs) {
      try {
        final data = doc.data();
        final location = data is Map && doc['location'] != null ? doc['location'] : null;
        if (location == null || location['latitude'] == null || location['longitude'] == null) continue;

        double driverLat = (location['latitude'] as num).toDouble();
        double driverLng = (location['longitude'] as num).toDouble();

        double distanceInMeters = Geolocator.distanceBetween(restaurantLat, restaurantLng, driverLat, driverLng);
        double distance = isKm ? (distanceInMeters / 1000) : (distanceInMeters / 1609.34);

        if (distance <= effectiveRadius) return true;
      } catch (e) {
        debugPrint("Skipping driver ${doc.id}: $e");
      }
    }
    return false;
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
        print('computeAndSaveEtaLocalFallback: wrote ETA for order ${order.id} -> '
            'prep=$prepMinutes, d2v=$driverToVendorMin, v2c=$vendorToCustomerMin, total=$total, eta=$estimatedAt');
      }
    } catch (e, st) {
      if (kDebugMode) {
        print('computeAndSaveEtaLocalFallback error: $e\n$st');
      }
    }
  }

  Future<void> decreaseOrderForSubscription() async {
    if (Constant.isSubscriptionEnable == true &&
        Constant.ownerModel!.subscriptionPlanId != null &&
        Constant.ownerModel!.subscriptionPlanId!.isNotEmpty &&
        Constant.ownerModel!.remainingOrders != '0' &&
        Constant.ownerModel!.remainingOrders != '-1' &&
        Constant.ownerModel!.remainingOrders != null) {
      int remainingBookings = int.parse(Constant.ownerModel!.remainingOrders!) - 1;

      Constant.ownerModel!.remainingOrders = remainingBookings.toString();
      await FireStoreUtils.updateOwner(Constant.ownerModel!);
    }
  }

  @override
  void onClose() {
    tabController.dispose();
    _newOrderSub?.cancel();
    _prepareOrderSub?.cancel();
    super.onClose();
  }

  @override
  void dispose() {
    _newOrderSub?.cancel();
    _prepareOrderSub?.cancel();
    super.dispose();
  }
}

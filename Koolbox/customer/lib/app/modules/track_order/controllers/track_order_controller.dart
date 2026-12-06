// ignore_for_file: depend_on_referenced_packages

import 'dart:async';
import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:customer/app/models/order_model.dart';
import 'package:customer/app/models/driver_user_model.dart';
import 'package:customer/app/models/owner_model.dart';
import 'package:customer/app/models/vendor_model.dart';
import 'package:customer/constant/collection_name.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/order_status.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:customer/services/wallet_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class TrackOrderController extends GetxController {
  RxBool isLoading = true.obs;
  Rx<OrderModel> orderModel = OrderModel().obs;

  RxString estimatedDeliveryTiming = "".obs;
  Timer? estimateDeliveryTimer;

  Rx<TextEditingController> otherReasonController = TextEditingController().obs;
  RxInt selectedIndex = 0.obs;
  List<dynamic> cancelReason = Constant.cancellationReason;

  Rx<OwnerModel> ownerModel = OwnerModel().obs;
  Rx<VendorModel> restaurantModel = VendorModel().obs;
  Rx<DriverUserModel> driverUserModel = DriverUserModel().obs;

  final MapController mapController = MapController();

  RxList<Marker> markers = <Marker>[].obs;
  RxList<LatLng> polyline = <LatLng>[].obs;

  /// Public route points consumed by the map view PolylineLayer.
  List<LatLng> get polylineCoordinates => polyline;
  List<LatLng> _activeOSMRoutePoints = [];

  DateTime _lastOSMReroute = DateTime.fromMillisecondsSinceEpoch(0);
  final Duration osmRerouteCooldown = const Duration(seconds: 20);
  final double osmDeviationDistance = 120;

  DateTime _lastCameraMove = DateTime.fromMillisecondsSinceEpoch(0);
  final Duration cameraThrottle = const Duration(milliseconds: 300);
  RxString packageName = "".obs;

  @override
  void onInit() {
    super.onInit();
    getArguments();
  }

  getPackageInfo() async {
    packageName.value = await Constant.getPackageName();
  }

  Future<void> getRestaurantAndOwnerData(String restaurantID) async {
    try {
      restaurantModel.value =
          (await FireStoreUtils.getRestaurant(restaurantID))!;
      final owner = await FireStoreUtils.getOwnerProfile(
          restaurantModel.value.ownerId.toString());
      if (owner != null) ownerModel.value = owner;
    } catch (e, stack) {
      developer.log('Error getting restaurant and owner data',
          error: e, stackTrace: stack);
    }
  }

  String? _lastOrderStatus;

  Future<void> getArguments() async {
    try {
      dynamic arguments = Get.arguments;
      if (arguments != null) {
        orderModel.value = arguments["bookingModel"];

        if (orderModel.value.id != null && orderModel.value.id!.isNotEmpty) {
          await getRestaurantAndOwnerData(orderModel.value.vendorId!);

          FireStoreUtils.fireStore
              .collection(CollectionName.orders)
              .doc(orderModel.value.id)
              .snapshots()
              .listen((orderEvent) {
            if (!orderEvent.exists) return;

            final newOrder = OrderModel.fromJson(orderEvent.data()!);

// 🔥 STATUS CHANGE DETECTED
            if (_lastOrderStatus != newOrder.orderStatus) {
              _lastOrderStatus = newOrder.orderStatus;

              // 🔥 CLEAR STALE STATE
              markers.clear(); // ✅ FIX MARKER ISSUE
              polyline.clear();
              _activeOSMRoutePoints.clear();

              _lastOSMReroute = DateTime.fromMillisecondsSinceEpoch(0);
            }

            orderModel.value = newOrder;

            /// ✅ ORDER COMPLETED → GO BACK
            if (orderModel.value.orderStatus == OrderStatus.orderComplete) {
              Get.back(); // or Get.offAllNamed(Routes.HOME)
              return;
            }

            /// 🚴 DRIVER LIVE UPDATE
            if (orderModel.value.driverId != null &&
                orderModel.value.driverId!.isNotEmpty) {
              FireStoreUtils.fireStore
                  .collection(CollectionName.driver)
                  .doc(orderModel.value.driverId)
                  .snapshots()
                  .listen((driverEvent) {
                if (driverEvent.exists) {
                  driverUserModel.value =
                      DriverUserModel.fromJson(driverEvent.data()!);
                  getOSMDirection();
                }
              });
            }
            onOrderUpdated();
          });
        } else {
          isLoading.value = false;
        }
      }
    } catch (e, stack) {
      developer.log('Error getting arguments', error: e, stackTrace: stack);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getOSMDirection() async {
    try {
      final driverLoc = driverUserModel.value.location;
      final restaurantLoc = orderModel.value.vendorAddress?.location;
      final customerLoc = orderModel.value.customerAddress?.location;
      getPackageInfo();
      if (driverLoc == null || restaurantLoc == null || customerLoc == null)
        return;

      final driverLatLng = LatLng(driverLoc.latitude!, driverLoc.longitude!);
      final restaurantLatLng =
          LatLng(restaurantLoc.latitude!, restaurantLoc.longitude!);
      final customerLatLng =
          LatLng(customerLoc.latitude!, customerLoc.longitude!);

      late LatLng origin;
      late LatLng destination;

      if (orderModel.value.orderStatus == OrderStatus.driverAssigned) {
        origin = restaurantLatLng;
        destination = customerLatLng;
      } else if (orderModel.value.orderStatus == OrderStatus.driverAccepted ||
          orderModel.value.orderStatus == OrderStatus.orderOnReady) {
        origin = driverLatLng;
        destination = restaurantLatLng;
      } else if (orderModel.value.orderStatus == OrderStatus.driverPickup) {
        origin = driverLatLng;
        destination = customerLatLng;
      } else {
        return;
      }

      _updateMarkers(driverLatLng, restaurantLatLng, customerLatLng);

      if (_activeOSMRoutePoints.isNotEmpty) {
        final deviated = isDriverDeviatedFromOSMRoute(driverLatLng);

        if (deviated &&
            DateTime.now().difference(_lastOSMReroute) > osmRerouteCooldown) {
          _lastOSMReroute = DateTime.now();
          await getRoute(origin, destination);
        } else {
          trimOSMPolylineByDriver(driverLatLng);
        }
      } else {
        await getRoute(origin, destination);
      }

      if (DateTime.now().difference(_lastCameraMove) > cameraThrottle) {
        _lastCameraMove = DateTime.now();
        mapController.move(origin, mapController.camera.zoom);
      }
    } catch (e, s) {
      developer.log("getOSMDirection error", error: e, stackTrace: s);
    }
  }

  void _updateMarkers(LatLng driver, LatLng restaurant, LatLng customer) {
    _setOSMMarker(
      key: const ValueKey('driver'),
      point: driver,
      size: 50,
      child: Image.asset("assets/icons/ic_bike.png"),
    );

    if (orderModel.value.orderStatus != OrderStatus.driverPickup) {
      _setOSMMarker(
        key: const ValueKey('restaurant'),
        point: restaurant,
        child: Image.asset("assets/icons/ic_drop_in_map.png"),
      );
    } else {
      markers.removeWhere((m) => m.key == const ValueKey('restaurant'));
    }

    if (orderModel.value.orderStatus == OrderStatus.driverPickup) {
      _setOSMMarker(
        key: const ValueKey('customer'),
        point: customer,
        child: Image.asset("assets/icons/ic_customer.png"),
      );
    } else {
      markers.removeWhere((m) => m.key == const ValueKey('customer'));
    }
  }

  bool isDriverDeviatedFromOSMRoute(LatLng driverPos) {
    double minDist = double.infinity;
    for (final p in _activeOSMRoutePoints) {
      final d = const Distance().as(LengthUnit.Meter, driverPos, p);
      if (d < minDist) minDist = d;
    }
    return minDist > osmDeviationDistance;
  }

  void trimOSMPolylineByDriver(LatLng driverPos) {
    if (_activeOSMRoutePoints.length < 2) return;

    int nearestIndex = 0;
    double minDist = double.infinity;

    for (int i = 0; i < _activeOSMRoutePoints.length; i++) {
      final d = const Distance()
          .as(LengthUnit.Meter, driverPos, _activeOSMRoutePoints[i]);
      if (d < minDist) {
        minDist = d;
        nearestIndex = i;
      }
    }

    if (nearestIndex > 0 && minDist < 70) {
      _activeOSMRoutePoints = _activeOSMRoutePoints.sublist(nearestIndex);
      polyline.value = List.from(_activeOSMRoutePoints);
    }
  }

  void _setOSMMarker(
      {required ValueKey key,
      required LatLng point,
      required Widget child,
      double size = 30}) {
    final index = markers.indexWhere((m) => m.key == key);
    final marker =
        Marker(key: key, point: point, width: size, height: size, child: child);
    if (index == -1) {
      markers.add(marker);
    } else {
      markers[index] = marker;
    }
  }

  Future<void> getRoute(LatLng start, LatLng end) async {
    try {
      final url = Uri.parse(
        'https://router.project-osrm.org/route/v1/driving/'
        '${start.longitude},${start.latitude};'
        '${end.longitude},${end.latitude}?geometries=geojson',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final coords = data['routes'][0]['geometry']['coordinates'];

        polyline.value = coords.map<LatLng>((c) => LatLng(c[1], c[0])).toList();
      }
    } catch (e) {
      developer.log("getRoute error: $e");
      polyline.clear();
    }
  }

  void onOrderUpdated() {
    updateEstimateDeliveryValues();

    final estimatedDelivery =
        orderModel.value.estimatedDeliveryTime?.estimatedDeliveryAt;
    if (estimatedDelivery != null) {
      startEstimateDeliveryTimer();
    } else {
      stopEstimateDeliveryTimer();
    }
  }

  void startEstimateDeliveryTimer() {
    if (estimateDeliveryTimer != null && estimateDeliveryTimer!.isActive)
      return;

    estimateDeliveryTimer = Timer.periodic(
      Duration(seconds: 1),
      (timer) {
        updateEstimateDeliveryValues();
      },
    );
  }

  void stopEstimateDeliveryTimer() {
    estimateDeliveryTimer?.cancel();
    estimateDeliveryTimer = null;
  }

  void updateEstimateDeliveryValues() {
    final order = orderModel.value;
    final eta = order.estimatedDeliveryTime;

    // 1️⃣ HANDLE ORDER STATUS FIRST
    switch (order.orderStatus) {
      case OrderStatus.orderPending:
        estimatedDeliveryTiming.value = "Waiting for restaurant to accept…".tr;
        return;

      case OrderStatus.orderRejected:
        estimatedDeliveryTiming.value = "Order rejected by restaurant".tr;
        return;

      case OrderStatus.orderCancel:
        estimatedDeliveryTiming.value = "Order cancelled".tr;
        return;

      case OrderStatus.orderComplete:
        estimatedDeliveryTiming.value = "Delivered".tr;
        return;

      case OrderStatus.driverRejected:
        estimatedDeliveryTiming.value = "No driver available".tr;
        return;
    }

    // 2️⃣ IF NO ETA AVAILABLE YET
    if (eta == null) {
      estimatedDeliveryTiming.value = "Calculating ETA…".tr;
      return;
    }

    // 3️⃣ EXTRACT EST ATTRIBUTES
    DateTime? estimatedAt;
    if (eta.estimatedDeliveryAt != null) {
      estimatedAt = eta.estimatedDeliveryAt!.toDate();
    }

    int totalMin = parseMinutesSafe(eta.totalMinutes);
    if (estimatedAt == null && totalMin > 0) {
      estimatedAt = DateTime.now().add(Duration(minutes: totalMin));
    }

    // 4️⃣ ETA LOGIC
    if (estimatedAt != null) {
      final now = DateTime.now();
      final diff = estimatedAt.difference(now);

      if (diff.inSeconds <= 0) {
        final lateMinutes = diff.inMinutes.abs();
        if (lateMinutes < 1) {
          estimatedDeliveryTiming.value = "Arriving now".tr;
        } else {
          estimatedDeliveryTiming.value =
              'late_minutes'.trParams({'minutes': lateMinutes.toString()});
        }
      } else if (diff.inMinutes < 1) {
        final arrivesAt =
            Constant.timestampToTime12Hour(Timestamp.fromDate(estimatedAt));
        estimatedDeliveryTiming.value = "arrives_at".trParams(
            {'difference': diff.inSeconds.toString(), 'arrives_at': arrivesAt});
      } else {
        final mins = diff.inMinutes;
        final arrivesAt =
            Constant.timestampToTime12Hour(Timestamp.fromDate(estimatedAt));
        estimatedDeliveryTiming.value = "arrives_min"
            .trParams({'minutes': mins.toString(), 'arrives_at': arrivesAt});
      }
    } else if (totalMin > 0) {
      estimatedDeliveryTiming.value =
          "total_min".trParams({'minute': totalMin.toString()});
    } else {
      estimatedDeliveryTiming.value = "";
    }
  }

  int parseMinutesSafe(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  Future<bool> cancelBooking(OrderModel booking) async {
    try {
      final reason = cancelReason[selectedIndex.value] != "Other"
          ? cancelReason[selectedIndex.value].toString()
          : "${cancelReason[selectedIndex.value]} : ${otherReasonController.value.text}";
      await WalletService().transitionOrder(
        orderId: booking.id!,
        action: 'customer_cancel',
        idempotencyKey: 'customer_cancel_${booking.id}',
        reason: reason,
      );
      booking
        ..orderStatus = OrderStatus.orderCancel
        ..customerStatus = 'cancelled'
        ..cancelledBy = FireStoreUtils.getCurrentUid()
        ..cancelledReason = reason;
      return true;
    } catch (e, stack) {
      developer.log('Error cancelling booking', error: e, stackTrace: stack);
      return false;
    }
  }
}

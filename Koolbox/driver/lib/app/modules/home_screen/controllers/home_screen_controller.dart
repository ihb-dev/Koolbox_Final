// ignore_for_file: unnecessary_null_comparison, deprecated_member_use, depend_on_referenced_packages, library_prefixes

import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:math' as math;
import 'dart:math';
import 'package:driver/app/models/customer_user_model.dart';
import 'package:driver/app/models/order_model.dart';
import 'package:driver/app/models/owner_model.dart';
import 'package:driver/app/models/positions_model.dart';
import 'package:driver/app/models/vendor_model.dart';
import 'package:driver/app/modules/home_screen/views/widget/reject_order.dart';
import 'package:driver/app/widget/global_widgets.dart';
import 'package:driver/app/widget/text_field_suffix_widget.dart';
import 'package:driver/app/widget/text_widget.dart';
import 'package:driver/constant/collection_name.dart';
import 'package:driver/constant/order_status.dart';
import 'package:driver/constant/send_notification.dart';
import 'package:driver/constant/show_toast_dialogue.dart';
import 'package:driver/constant_widget/round_shape_button.dart';
import 'package:driver/dependancy/GeoFlutterFire2/src/geoflutterfire2.dart';
import 'package:driver/dependancy/GeoFlutterFire2/src/point.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/font_family.dart';
import 'package:driver/themes/screen_size.dart';
import 'package:driver/utils/dark_theme_provider.dart';
import 'package:driver/utils/polyline_decoder.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart' as osmMap;

import 'package:driver/app/models/driver_user_model.dart';
import 'package:driver/app/models/location_lat_lng.dart';
import 'package:driver/constant/constant.dart';
import 'package:get/get.dart';
import 'package:driver/utils/fire_store_utils.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart' as latlang;
import 'package:location/location.dart' as loc;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;

class HomeScreenController extends GetxController with WidgetsBindingObserver {
  // --- UI / state ---
  RxBool driverStatus = false.obs;
  RxBool isLoading = true.obs;
  RxBool isBottomSheetOpen = false.obs;
  RxBool isBottomSheetOpenDetail = false.obs;
  RxBool isOrderDataLoading = true.obs;
  RxBool isRestaurantDataLoading = true.obs;

  Rx<TextEditingController> otherRejectReasonController =
      TextEditingController().obs;
  RxString selectedRejectOrderReason = "".obs;

  Rx<VendorModel> restaurantModel = VendorModel().obs;
  Rx<CustomerUserModel> customerModel = CustomerUserModel().obs;
  Rx<OwnerModel> ownerModel = OwnerModel().obs;
  Rx<DriverUserModel> driverUserModel = DriverUserModel().obs;
  Rx<OrderModel> orderModel = OrderModel().obs;
  RxList<dynamic> rejectOrderList = <dynamic>[].obs;

  // Multi-order support
  RxList<OrderModel> activeOrders = <OrderModel>[].obs;
  final Map<String, StreamSubscription> _orderSubs = {};
  final Map<String, VendorModel> restaurantDataMap = {};
  final Map<String, CustomerUserModel> customerDataMap = {};
  final Map<String, OwnerModel> ownerDataMap = {};

  // Horizontal pager for orders
  // Track last order status to detect changes and force reroute

  // --- Location ---
  final loc.Location location = loc.Location();

  // --- Map & markers ---
  BitmapDescriptor? dropIcon;
  BitmapDescriptor? bikeIcon;
  BitmapDescriptor? customerIcon;

  // Throttle camera moves
  DateTime _lastCameraFollow = DateTime.fromMillisecondsSinceEpoch(0);
  final Duration cameraFollowThrottle = const Duration(milliseconds: 200);

  // --- Routing & polyline ---
  DateTime _lastRerouteTime = DateTime.fromMillisecondsSinceEpoch(0);

  // Google Map specific
  GoogleMapController? mapController;
  RxMap<PolylineId, Polyline> polyLines = <PolylineId, Polyline>{}.obs;
  RxMap<String, Marker> markers = <String, Marker>{}.obs;

  // OSM map
  osmMap.MapController osmMapController = osmMap.MapController();
  RxList<osmMap.Marker> osmMarkers = <osmMap.Marker>[].obs;

  // --- Misc caching / throttles ---
  DateTime _lastFirestoreUpdate = DateTime.fromMillisecondsSinceEpoch(0);
  final Duration firestoreThrottle = const Duration(seconds: 3);

  // route caching to reduce Directions calls
  String? _cachedRouteHash;
  DateTime? _cachedRouteTime;
  final Duration cachedRouteTTL = const Duration(minutes: 20);
  List<LatLng>? _cachedPolylineCoordinates;

  // OSM route caching
  String? _osmCachedRouteHash;
  DateTime? _osmCachedRouteTime;
  List<latlang.LatLng>? _osmCachedPolyline;
  DateTime _lastOsmRouteFetch = DateTime.fromMillisecondsSinceEpoch(0);
  static const Duration _osmRouteThrottle = Duration(seconds: 15);

  // Marker animation
  int _markerAnimId = 0;
  LatLng? _lastDriverPos;

  // Timers
  String? _activeTimerOrderId;
  RxInt remainingSeconds = 0.obs;
  Timer? timer;

  // -------------------- Lifecycle --------------------
  @override
  void onInit() {
    osmMapController = osmMap.MapController();
    // Third layer of presence detection (Flutter). Primary mechanisms are
    // the native PresenceService (Android onTaskRemoved) and
    // applicationWillTerminate (iOS). This covers graceful detached states
    // where the Dart VM is still alive.
    WidgetsBinding.instance.addObserver(this);
    setData();
    super.onInit();
  }

  @override
  void onClose() {
    try {
      timer?.cancel();
      stopAllStackedTimers();
    } catch (e) {
      developer.log('Error cancelling timer', error: e);
    }
    _driverSub?.cancel();
    _orderSub?.cancel();
    for (final sub in _orderSubs.values) {
      sub.cancel();
    }
    _orderSubs.clear();
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  // On engine detach, best-effort mark the driver offline. Primary reliable
  // paths live in native code (see PresenceService.kt / AppDelegate.swift).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.detached) {
      _markOfflineOnExit();
    }
  }

  void _markOfflineOnExit() {
    try {
      final uid = FireStoreUtils.getCurrentUid();
      if (uid == null || uid.isEmpty) return;
      // Guard: don't flip offline if a delivery is in progress.
      final busyStatuses = {
        OrderStatus.driverAssigned,
        OrderStatus.driverAccepted,
        OrderStatus.driverPickup,
      };
      final currentOrderStatus = orderModel.value.orderStatus;
      final hasActiveOrders =
          (Constant.driverUserModel?.activeOrderIds?.isNotEmpty ?? false);
      if ((currentOrderStatus != null &&
              busyStatuses.contains(currentOrderStatus)) ||
          hasActiveOrders) {
        return;
      }
      try {
        Constant.driverUserModel?.isOnline = false;
        Constant.isDriverOnline.value = false;
      } catch (_) {}
      FirebaseFirestore.instance
          .collection(CollectionName.driver)
          .doc(uid)
          .update({'isOnline': false});
    } catch (e, stack) {
      developer.log('Error marking driver offline on app exit',
          error: e, stackTrace: stack);
    }
  }

  @override
  void dispose() {
    try {
      timer?.cancel();
      stopAllStackedTimers();
    } catch (e) {
      developer.log('Error cancelling timer', error: e);
    }
    _driverSub?.cancel();
    _orderSub?.cancel();
    for (final sub in _orderSubs.values) {
      sub.cancel();
    }
    _orderSubs.clear();
    super.dispose();
  }

  // -------------------- Initialization --------------------
  Future<void> setData() async {
    await loadPackageName();
    await getDriverOrder();

    await updateCurrentLocation();
    isLoading.value = false;
    update();
  }

  RxString packageName = ''.obs;

  Future<void> loadPackageName() async {
    final info = await PackageInfo.fromPlatform();
    packageName.value = info.packageName;
  }

  Future<void> addMarkerSetup() async {
    try {
      final Uint8List dropUint8List = await Constant()
          .getBytesFromAsset('assets/icons/ic_drop_in_map.png', 80);
      final Uint8List bikeUint8List =
          await Constant().getBytesFromAsset('assets/icons/ic_bike.png', 80);
      final Uint8List customerUint8List = await Constant()
          .getBytesFromAsset('assets/icons/ic_customer.png', 80);

      dropIcon = BitmapDescriptor.fromBytes(dropUint8List);
      bikeIcon = BitmapDescriptor.fromBytes(bikeUint8List);
      customerIcon = BitmapDescriptor.fromBytes(customerUint8List);
    } catch (e, stack) {
      developer.log("Error in addMarkerSetup", error: e, stackTrace: stack);
      ShowToastDialog.showToast("${"Failed to load marker icons:".tr} $e");
    }
  }

  StreamSubscription<loc.LocationData>? _locationSub;

  Rx<LocationLatLng> locationDataConstant = LocationLatLng().obs;

  Future<void> updateCurrentLocation() async {
    loc.PermissionStatus permission = await location.hasPermission();
    if (permission != loc.PermissionStatus.granted) {
      permission = await location.requestPermission();
    }
    if (permission != loc.PermissionStatus.granted) return;

    await location.enableBackgroundMode(enable: true);

    await location.changeSettings(
      accuracy: loc.LocationAccuracy.high,
      interval: 8000,
      // 🔥 FIX: avoid too-large distanceFilter blocking nearby updates
      distanceFilter: (() {
        final parsed =
            double.tryParse(Constant.driverLocationUpdate.toString()) ?? 10.0;
        // cap to keep driver moving updates smooth in city
        return parsed > 25 ? 25.0 : parsed;
      })(),
    );

    // ✅ prevent multiple listeners
    _locationSub?.cancel();

    _locationSub = location.onLocationChanged.listen((data) async {
      if (data.latitude == null || data.longitude == null) return;

      // 🔥 allow updates even when accuracy fluctuates slightly
      if ((data.accuracy ?? 0) > 60) return;
      locationDataConstant.value =
          LocationLatLng(latitude: data.latitude!, longitude: data.longitude!);
      await updateDriverFirestore(data);
    });
  }

  Future<void> updateDriverFirestore(loc.LocationData data) async {
    if (DateTime.now().difference(_lastFirestoreUpdate) < firestoreThrottle)
      return;
    _lastFirestoreUpdate = DateTime.now();

    final driver = await FireStoreUtils.getDriverUserProfile(
        FireStoreUtils.getCurrentUid());
    if (driver == null) return;

    driver.location =
        LocationLatLng(latitude: data.latitude!, longitude: data.longitude!);
    final GeoFirePoint geo = GeoFlutterFire()
        .point(latitude: data.latitude!, longitude: data.longitude!);
    driver.position = Positions(geoPoint: geo.geoPoint, geohash: geo.hash);
    driver.rotation = data.heading;

    await FireStoreUtils.updateDriverUser(driver);
  }

  // -------------------- Orders listener & public APIs --------------------

  StreamSubscription? _driverSub;
  StreamSubscription? _orderSub;
  String? _listeningOrderId;
  String? _lastOrderStatus;

  Future<void> getDriverOrder() async {
    try {
      // 🔥 cancel previous driver listener
      await _driverSub?.cancel();

      _driverSub = FireStoreUtils.fireStore
          .collection(CollectionName.driver)
          .doc(FireStoreUtils.getCurrentUid())
          .snapshots()
          .listen((event) async {
        try {
          if (!event.exists) {
            _clearOrderState();
            return;
          }

          // ================= DRIVER UPDATE =================
          driverUserModel.value = DriverUserModel.fromJson(event.data()!);

          driverStatus.value = driverUserModel.value.isOnline ?? false;
          Constant.isDriverOnline.value =
              driverUserModel.value.isOnline ?? false;
          Constant.driverUserModel = driverUserModel.value;

          final loc = driverUserModel.value.location;

          // ================= OFFLINE =================
          if (driverUserModel.value.isOnline != true) {
            _clearOrderState();
            await _orderSub?.cancel();
            _listeningOrderId = null;
            return;
          }

          // ================= NO LOCATION =================
          if (loc == null || loc.latitude == null || loc.longitude == null) {
            developer.log("Driver location not available yet");
            return;
          }

          final driverLatLng = LatLng(loc.latitude!, loc.longitude!);

          // =========================================================
          // 🚀 LIVE NAVIGATION (RUNS ON EVERY DRIVER UPDATE)
          // =========================================================

          if (_listeningOrderId != null &&
              _listeningOrderId!.isNotEmpty &&
              orderModel.value.id != null) {
            if (Constant.selectedMap == "Google Map") {
              // update marker always
              updateGoogleDriverMarker(driverLatLng);

              // 🚨 IMPORTANT — ALWAYS attempt trim when route exists
              if (_isRouteReady && _activeGoogleRoutePoints.length > 2) {
                trimGooglePolylineByDriver(driverLatLng);
              }
            } else {
              // OSM: update driver marker cheaply, throttle route API calls
              _updateOSMDriverMarker(driverLatLng);
              if (DateTime.now().difference(_lastOsmRouteFetch) >
                  _osmRouteThrottle) {
                await getOSMDirection();
              }
            }
          }

          // ================= ORDER HANDLING =================
          final allOrderIds = (driverUserModel.value.activeOrderIds ?? [])
              .map((e) => e.toString())
              .where((e) => e.isNotEmpty)
              .toList();

          // Sync listeners for all active orders
          _syncAllOrderListeners(allOrderIds);

          final currentOrderId =
              allOrderIds.isNotEmpty ? allOrderIds.first : null;

          // 🚫 no order assigned
          if (currentOrderId == null || currentOrderId.isEmpty) {
            _clearOrderState();
            await _orderSub?.cancel();
            _listeningOrderId = null;
            return;
          }

          // 🛑 prevent duplicate order listeners
          if (_listeningOrderId == currentOrderId) {
            return;
          }

          // 🔥 switch to new order
          isOrderDataLoading.value = true;
          _listeningOrderId = currentOrderId;
          await _orderSub?.cancel();
          developer.log("📦 Setting up order listener for $currentOrderId");

          // =========================================================
          // 📦 ORDER LISTENER (ONLY ORDER STATE)
          // =========================================================
          _orderSub = FireStoreUtils.fireStore
              .collection(CollectionName.orders)
              .doc(currentOrderId)
              .snapshots()
              .listen((orderEvent) async {
            try {
              if (!orderEvent.exists) {
                developer.log("📦 Order $currentOrderId does not exist");
                _clearOrderState();
                return;
              }

              final newOrder = OrderModel.fromJson(orderEvent.data()!);
              developer.log(
                  "📦 Order $currentOrderId status=${newOrder.orderStatus} driverId=${newOrder.driverId}");

              // 🚫 not my order (auto-rejected / reassigned)
              if (newOrder.driverId != FireStoreUtils.getCurrentUid()) {
                developer
                    .log("📦 Order $currentOrderId not my order — removing");
                _removeOrderAndSwitchNext(currentOrderId);
                return;
              }

              // 🚫 completed/cancelled
              if (newOrder.orderStatus == OrderStatus.orderComplete ||
                  newOrder.orderStatus == OrderStatus.orderCancel) {
                developer.log("📦 Order $currentOrderId finished — removing");
                _removeOrderAndSwitchNext(currentOrderId);
                return;
              }

              orderModel.value = newOrder;

              // Ensure primary order is in activeOrders immediately
              final idx =
                  activeOrders.indexWhere((o) => o.id == currentOrderId);
              if (idx >= 0) {
                activeOrders[idx] = newOrder;
              } else {
                activeOrders.insert(0, newOrder);
              }

              timerForAssignedOrder(currentOrderId);
              bool statusChanged = _lastOrderStatus != newOrder.orderStatus;
              _lastOrderStatus = newOrder.orderStatus;

              if (statusChanged) {
                developer.log("🔄 Order status changed — forcing reroute");

                // clear old route safely
                _activeGoogleRoutePoints.clear();
                polyLines.clear();
                _lastNearestIndex = 0;
                _isRouteReady = false;
              }

              await restaurantAndCustomerData(
                  orderModel.value.vendorId.toString(),
                  orderModel.value.customerId.toString());

              // Sync data maps for stacked UI
              if (restaurantModel.value.id != null) {
                restaurantDataMap[currentOrderId] = restaurantModel.value;
              }
              if (customerModel.value.id != null) {
                customerDataMap[currentOrderId] = customerModel.value;
              }
              if (ownerModel.value.id != null) {
                ownerDataMap[currentOrderId] = ownerModel.value;
              }

              getTotalTax();

              // =========================================================
              // 🗺️ BUILD ROUTE ONLY FIRST TIME
              // Use fresh driver location (not stale closure value)
              // =========================================================
              final currentLoc = driverUserModel.value.location;
              final currentDriverLatLng = (currentLoc != null &&
                      currentLoc.latitude != null &&
                      currentLoc.longitude != null)
                  ? LatLng(currentLoc.latitude!, currentLoc.longitude!)
                  : null;

              if (Constant.selectedMap == "Google Map") {
                if (currentDriverLatLng != null) {
                  updateGoogleDriverMarker(currentDriverLatLng);
                  if (_activeGoogleRoutePoints.isNotEmpty) {
                    trimGooglePolylineByDriver(currentDriverLatLng);
                  }
                }

                if (_activeGoogleRoutePoints.isEmpty || statusChanged) {
                  await getDirections(forceReroute: true);
                }
              } else {
                if (statusChanged || polyline.isEmpty) {
                  await getOSMDirection(forceReroute: statusChanged);
                }
              }

              isOrderDataLoading.value = false;
              update();
            } catch (e, stack) {
              developer.log("Order listener error",
                  error: e, stackTrace: stack);
            }
          });

          update();
        } catch (e, stack) {
          developer.log("Driver listener error", error: e, stackTrace: stack);
        }
      });
    } catch (e) {
      _clearOrderState();
    }
  }

  void _removeOrderAndSwitchNext(String orderId) {
    activeOrders.removeWhere((o) => o.id == orderId);
    restaurantDataMap.remove(orderId);
    customerDataMap.remove(orderId);
    ownerDataMap.remove(orderId);
    stopStackedTimer(orderId);

    if (orderModel.value.id == orderId) {
      stopTimer();
      if (activeOrders.isNotEmpty) {
        switchToOrder(activeOrders.first.id.toString());
      } else {
        _clearOrderState();
      }
    }

    isOrderDataLoading.value = false;
    update();
  }

  void _clearOrderState() {
    polyLines.clear();
    markers.clear();
    osmMarkers.clear();
    polyline.clear();
    orderModel.value = OrderModel();
    activeOrders.clear();
    for (final sub in _orderSubs.values) {
      sub.cancel();
    }
    _orderSubs.clear();
    restaurantDataMap.clear();
    customerDataMap.clear();
    ownerDataMap.clear();
    stopTimer();
    stopAllStackedTimers();
    isOrderDataLoading.value = false;
    _cachedRouteHash = null;
    _cachedPolylineCoordinates = null;
    _osmCachedRouteHash = null;
    _osmCachedPolyline = null;

    _isRouteReady = false;
    _activeGoogleRoutePoints.clear();
    _lastNearestIndex = 0;

    update();
  }

  void _syncAllOrderListeners(List<String> orderIds) {
    // Remove listeners for orders no longer active
    final staleIds =
        _orderSubs.keys.where((id) => !orderIds.contains(id)).toList();
    for (final id in staleIds) {
      _orderSubs[id]?.cancel();
      _orderSubs.remove(id);
      activeOrders.removeWhere((o) => o.id == id);
      restaurantDataMap.remove(id);
      customerDataMap.remove(id);
      ownerDataMap.remove(id);
    }

    // Add listeners for new orders
    for (final orderId in orderIds) {
      if (_orderSubs.containsKey(orderId)) continue;

      _orderSubs[orderId] = FireStoreUtils.fireStore
          .collection(CollectionName.orders)
          .doc(orderId)
          .snapshots()
          .listen((snap) async {
        try {
          if (!snap.exists) {
            _removeOrderAndSwitchNext(orderId);
            return;
          }
          final order = OrderModel.fromJson(snap.data()!);
          if (order.driverId != FireStoreUtils.getCurrentUid()) {
            _removeOrderAndSwitchNext(orderId);
            return;
          }
          if (order.orderStatus == OrderStatus.orderComplete ||
              order.orderStatus == OrderStatus.orderCancel) {
            _removeOrderAndSwitchNext(orderId);
            return;
          }

          final idx = activeOrders.indexWhere((o) => o.id == orderId);
          if (idx >= 0) {
            activeOrders[idx] = order;
          } else {
            activeOrders.add(order);
          }

          // Load restaurant/customer data if not cached
          if (!restaurantDataMap.containsKey(orderId)) {
            final restaurant =
                await FireStoreUtils.getRestaurant(order.vendorId.toString());
            if (restaurant != null) restaurantDataMap[orderId] = restaurant;
            final customer = await FireStoreUtils.getCustomerUserData(
                order.customerId.toString());
            if (customer != null) customerDataMap[orderId] = customer;
            final owner = await FireStoreUtils.getOwnerProfile(
                restaurant?.ownerId.toString() ?? '');
            if (owner != null) ownerDataMap[orderId] = owner;
            activeOrders.refresh();
          }
        } catch (e) {
          developer.log("Error in multi-order listener for $orderId", error: e);
        }
      });
    }
  }

  Future<void> updateDriverIsOnline() async {
    try {
      final driver = Constant.driverUserModel;
      if (driver == null) return;

      if (!driverStatus.value && (driver.activeOrderIds?.isNotEmpty ?? false)) {
        // Assignment state is server-owned. A driver must finish or explicitly
        // reject every active order before going offline.
        driverStatus.value = true;
        Constant.isDriverOnline.value = true;
        ShowToastDialog.showToast(
            "Finish or reject your active orders before going offline.".tr);
        update();
        return;
      }

      final previousOnline = driver.isOnline ?? false;
      driver.isOnline = driverStatus.value;
      if (driverStatus.value) {
        updateCurrentLocation();
      } else {
        _clearOrderState();
        update();
      }

      if (!await FireStoreUtils.updateDriverUser(driver)) {
        driver.isOnline = previousOnline;
        driverStatus.value = previousOnline;
        Constant.isDriverOnline.value = previousOnline;
        update();
      }
    } catch (e, stack) {
      developer.log("Error in updateDriverIsOnline",
          error: e, stackTrace: stack);
    }
  }

  Future<void> openGoogleMaps() async {
    ShowToastDialog.showLoader('Please Wait..'.tr);
    try {
      String googleMapsUrl = "";

      if (orderModel.value.orderStatus == OrderStatus.driverAssigned ||
          orderModel.value.orderStatus == OrderStatus.driverAccepted) {
        googleMapsUrl =
            "https://www.google.com/maps/dir/?api=1&origin=${driverUserModel.value.location!.latitude},${driverUserModel.value.location!.longitude}&destination=${orderModel.value.vendorAddress!.location!.latitude},${orderModel.value.vendorAddress!.location!.longitude}&travelmode=driving";
      } else if (orderModel.value.orderStatus == OrderStatus.driverPickup) {
        googleMapsUrl =
            "https://www.google.com/maps/dir/?api=1&origin=${driverUserModel.value.location!.latitude},${driverUserModel.value.location!.longitude}&destination=${orderModel.value.customerAddress!.location!.latitude},${orderModel.value.customerAddress!.location!.longitude}&travelmode=driving";
      }

      final uri = Uri.parse(googleMapsUrl);
      if (await canLaunchUrl(uri)) {
        ShowToastDialog.closeLoader();
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch $googleMapsUrl';
      }
    } catch (e, stack) {
      developer.log("Error in openGoogleMaps", error: e, stackTrace: stack);
      ShowToastDialog.closeLoader();
    }
  }

  bool _isFetchingRoute = false;

  // -------------------- Google Directions & Polyline --------------------
  Future<void> getDirections({bool forceReroute = false}) async {
    try {
      if (_isFetchingRoute && !forceReroute) return;

      _isFetchingRoute = true;
      if (orderModel.value.id == null) return;

      final driverLoc = driverUserModel.value.location;
      final restaurantLoc = orderModel.value.vendorAddress?.location;
      final customerLoc = orderModel.value.customerAddress?.location;

      if (driverLoc == null || restaurantLoc == null || customerLoc == null) {
        return;
      }

      // =========================================================
      // 🚀 SMART CACHE GUARD (allow reroute if driver moved far)
      // =========================================================
      if (!forceReroute &&
          _cachedRouteTime != null &&
          DateTime.now().difference(_cachedRouteTime!) <
              const Duration(minutes: 3)) {
        if (_cachedPolylineCoordinates != null &&
            _cachedPolylineCoordinates!.isNotEmpty) {
          final firstPoint = _cachedPolylineCoordinates!.first;

          final distFromRouteStart = calculateDistanceMeters(
            driverLoc.latitude!,
            driverLoc.longitude!,
            firstPoint.latitude,
            firstPoint.longitude,
          );

          // 🚨 driver still near start → skip API
          if (distFromRouteStart < 120) {
            return;
          }
        } else {
          return;
        }
      }

      // =========================================================
      // 🎯 DETERMINE ROUTE
      // =========================================================
      late PointLatLng origin;
      late PointLatLng destination;

      switch (orderModel.value.orderStatus) {
        case OrderStatus.driverAssigned:
          origin =
              PointLatLng(restaurantLoc.latitude!, restaurantLoc.longitude!);
          destination =
              PointLatLng(customerLoc.latitude!, customerLoc.longitude!);
          break;

        case OrderStatus.driverAccepted:
        case OrderStatus.orderOnReady:
          origin = PointLatLng(driverLoc.latitude!, driverLoc.longitude!);
          destination =
              PointLatLng(restaurantLoc.latitude!, restaurantLoc.longitude!);
          break;

        case OrderStatus.driverPickup:
          origin = PointLatLng(driverLoc.latitude!, driverLoc.longitude!);
          destination =
              PointLatLng(customerLoc.latitude!, customerLoc.longitude!);
          break;

        default:
          return;
      }

      String round6(double v) => v.toStringAsFixed(4);

      final routeHash =
          '${round6(origin.latitude)},${round6(origin.longitude)}-'
          '${round6(destination.latitude)},${round6(destination.longitude)}';
      // =========================================================
      // 🚀 SERVE FROM CACHE
      // =========================================================
      if (!forceReroute &&
          _cachedRouteHash == routeHash &&
          _cachedPolylineCoordinates != null &&
          _cachedRouteTime != null &&
          DateTime.now().difference(_cachedRouteTime!) < cachedRouteTTL) {
        _activeGoogleRoutePoints = List.from(_cachedPolylineCoordinates!);
        addPolyLine(_activeGoogleRoutePoints);
        return;
      }

      // =========================================================
      // 🌐 NETWORK CALL (only when required)
      // =========================================================
      _lastRerouteTime = DateTime.now();

      final polylineCoordinates = await Constant.fetchGoogleRoute(
          origin, destination, forceReroute,
          waypoints: []);

      if (polylineCoordinates.isEmpty) return;

      // 🔥 Uber smoothing pipeline
      final simplified = _rdpSimplify(polylineCoordinates, 6.0);
      final densified = _densify(simplified, 12.0);

      // =========================================================
      // 💾 CACHE UPDATE
      // =========================================================
      _cachedRouteHash = routeHash;
      _cachedRouteTime = DateTime.now();
      _cachedPolylineCoordinates = List.from(densified);

      // =========================================================
      // 🗺️ APPLY ROUTE
      // =========================================================
      _activeGoogleRoutePoints = List.from(densified);
      _lastNearestIndex = 0;
      _isRouteReady = true; // 🔥 IMPORTANT
      addPolyLine(_activeGoogleRoutePoints);

      _updateGoogleMarkers(
        restaurantLoc,
        customerLoc,
        LocationLatLng(
          latitude: driverLoc.latitude!,
          longitude: driverLoc.longitude!,
        ),
      );
    } catch (e, stack) {
      developer.log("getDirections error", error: e, stackTrace: stack);
    } finally {
      _isFetchingRoute = false;
    }
  }

  void addPolyLine(List<LatLng> polylineCoordinates) {
    if (polylineCoordinates.length < 2) return;

    const id = PolylineId("poly");

    // 🔥 REMOVE first (forces repaint)
    polyLines.remove(id);

    polyLines[id] = Polyline(
      polylineId: id,
      color: AppThemeData.primary300,
      width: 5,
      geodesic: true,
      points: List<LatLng>.from(polylineCoordinates),
    );

    update();
  }

  int _lastNearestIndex = 0;
  bool _isRouteReady = false;
  static const double _rerouteThreshold = 150;
  List<LatLng> _activeGoogleRoutePoints = [];

  void trimGooglePolylineByDriver(LatLng driverPos) {
    if (!_isRouteReady || _activeGoogleRoutePoints.length < 2) return;

    // 🛡️ SAFETY: recompute nearest index
    int nearestIndex = _findNearestRouteIndex(driverPos);

    // 🛡️ HARD CLAMP (CRITICAL FIX)
    if (nearestIndex >= _activeGoogleRoutePoints.length) {
      nearestIndex = _activeGoogleRoutePoints.length - 1;
    }
    if (nearestIndex < 0) {
      nearestIndex = 0;
    }

    // 🛡️ prevent backward movement
    if (nearestIndex < _lastNearestIndex) {
      nearestIndex = _lastNearestIndex;
    } else {
      _lastNearestIndex = nearestIndex;
    }

    // 🛡️ FINAL SAFETY BEFORE ACCESS
    if (_activeGoogleRoutePoints.isEmpty ||
        nearestIndex >= _activeGoogleRoutePoints.length) {
      return;
    }

    final routePoint = _activeGoogleRoutePoints[nearestIndex];

    final distFromRoute = calculateDistanceMeters(
      driverPos.latitude,
      driverPos.longitude,
      routePoint.latitude,
      routePoint.longitude,
    );

    // 🏁 destination reached
    if (_activeGoogleRoutePoints.length <= 3 && distFromRoute < 25) {
      debugPrint("🏁 Driver reached destination — clearing route");

      _activeGoogleRoutePoints.clear();
      _lastNearestIndex = 0;
      _isRouteReady = false;
      polyLines.clear();
      update();
      return;
    }

    // 🚨 reroute if far away
    if (distFromRoute > _rerouteThreshold) {
      if (DateTime.now().difference(_lastRerouteTime) >
          const Duration(seconds: 25)) {
        _lastRerouteTime = DateTime.now();
        getDirections(forceReroute: true);
      }
      return;
    }

    // ✂️ trim safely
    if (nearestIndex > 0 && nearestIndex < _activeGoogleRoutePoints.length) {
      _activeGoogleRoutePoints = _activeGoogleRoutePoints.sublist(nearestIndex);

      // 🔥 RESET index after trim (VERY IMPORTANT)
      _lastNearestIndex = 0;

      addPolyLine(_activeGoogleRoutePoints);
    }
  }

  int _findNearestRouteIndex(LatLng driverPos) {
    if (_activeGoogleRoutePoints.isEmpty) return 0;

    double minDist = double.infinity;
    int nearestIndex = 0;

    // 🔥 FULL SCAN (fixes stuck polyline)
    for (int i = 0; i < _activeGoogleRoutePoints.length; i++) {
      final p = _activeGoogleRoutePoints[i];

      final dist = calculateDistanceMeters(
        driverPos.latitude,
        driverPos.longitude,
        p.latitude,
        p.longitude,
      );

      if (dist < minDist) {
        minDist = dist;
        nearestIndex = i;
      }
    }

    return nearestIndex;
  }

  double _deg2rad(double deg) => deg * (math.pi / 180);

  double calculateDistanceMeters(
      double lat1, double lon1, double lat2, double lon2) {
    const double R = 6371000; // meters
    final dLat = _deg2rad(lat2 - lat1);
    final dLon = _deg2rad(lon2 - lon1);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_deg2rad(lat1)) *
            cos(_deg2rad(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  void _updateGoogleMarkers(LocationLatLng restaurantLoc,
      LocationLatLng customerLoc, LocationLatLng driverLoc) {
    markers.clear();

    markers['driver'] = Marker(
      markerId: const MarkerId('driver'),
      position: LatLng(driverLoc.latitude!, driverLoc.longitude!),
      icon: bikeIcon ?? BitmapDescriptor.defaultMarker,
      anchor: const Offset(0.5, 0.5),
    );

    if (orderModel.value.orderStatus == OrderStatus.driverAssigned ||
        orderModel.value.orderStatus == OrderStatus.driverAccepted ||
        orderModel.value.orderStatus == OrderStatus.orderOnReady) {
      markers['restaurant'] = Marker(
        markerId: const MarkerId('restaurant'),
        position: LatLng(restaurantLoc.latitude!, restaurantLoc.longitude!),
        icon: dropIcon ?? BitmapDescriptor.defaultMarker,
      );
    }

    if (orderModel.value.orderStatus == OrderStatus.driverAssigned ||
        orderModel.value.orderStatus == OrderStatus.driverPickup) {
      markers['customer'] = Marker(
        markerId: const MarkerId('customer'),
        position: LatLng(customerLoc.latitude!, customerLoc.longitude!),
        icon: customerIcon ?? BitmapDescriptor.defaultMarker,
      );
    }

    update();
  }

  void updateGoogleDriverMarker(LatLng pos) {
    final LatLng from = _lastDriverPos ?? pos;
    if (_lastDriverPos == null) {
      markers['driver'] = Marker(
          markerId: const MarkerId('driver'),
          position: pos,
          icon: bikeIcon ?? BitmapDescriptor.defaultMarker,
          anchor: const Offset(0.5, 0.5));
      _lastDriverPos = pos;
      update();
    } else {
      final distance = _calculateDistanceMeters(
          from.latitude, from.longitude, pos.latitude, pos.longitude);
      if (distance < 2.0) {
        markers['driver'] = Marker(
            markerId: const MarkerId('driver'),
            position: pos,
            icon: bikeIcon ?? BitmapDescriptor.defaultMarker,
            anchor: const Offset(0.5, 0.5));
        _lastDriverPos = pos;
        update();
      } else {
        _animateDriverMarker(from, pos,
            steps: (distance > 50 ? 20 : 8),
            duration: const Duration(milliseconds: 600));
      }
    }

    if (DateTime.now().difference(_lastCameraFollow) > cameraFollowThrottle) {
      _lastCameraFollow = DateTime.now();
      final zoom = _calculateZoomForRoute(pos);
      mapController?.animateCamera(CameraUpdate.newLatLngZoom(pos, zoom));
    }
  }

  Future<void> _animateDriverMarker(LatLng from, LatLng to,
      {int steps = 8,
      Duration duration = const Duration(milliseconds: 600)}) async {
    _markerAnimId++;
    final int animId = _markerAnimId;
    final double latStep = (to.latitude - from.latitude) / steps;
    final double lngStep = (to.longitude - from.longitude) / steps;
    final int stepDelay = (duration.inMilliseconds / steps).round();

    for (int i = 1; i <= steps; i++) {
      if (animId != _markerAnimId) return;
      final LatLng pos =
          LatLng(from.latitude + latStep * i, from.longitude + lngStep * i);
      markers['driver'] = Marker(
          markerId: const MarkerId('driver'),
          position: pos,
          icon: bikeIcon ?? BitmapDescriptor.defaultMarker,
          anchor: const Offset(0.5, 0.5));
      update();
      await Future.delayed(Duration(milliseconds: stepDelay));
    }

    _lastDriverPos = to;
  }

  // -------------------- OSM Marker --------------------
  DateTime _lastCameraMove = DateTime.fromMillisecondsSinceEpoch(0);
  final Duration cameraThrottle = const Duration(milliseconds: 300);

  Future<void> getOSMDirection({bool forceReroute = false}) async {
    try {
      final driverLoc = driverUserModel.value.location;
      final restaurantLoc = orderModel.value.vendorAddress?.location;
      final customerLoc = orderModel.value.customerAddress?.location;

      if (driverLoc == null || restaurantLoc == null || customerLoc == null)
        return;

      final driverLatLng =
          latlang.LatLng(driverLoc.latitude!, driverLoc.longitude!);
      final restaurantLatLng =
          latlang.LatLng(restaurantLoc.latitude!, restaurantLoc.longitude!);
      final customerLatLng =
          latlang.LatLng(customerLoc.latitude!, customerLoc.longitude!);

      late latlang.LatLng origin;
      late latlang.LatLng destination;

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

      // Cache check — skip OSRM API if route hash unchanged and cache fresh
      String r4(double v) => v.toStringAsFixed(4);
      final routeHash =
          '${r4(origin.latitude)},${r4(origin.longitude)}-${r4(destination.latitude)},${r4(destination.longitude)}';

      if (!forceReroute &&
          _osmCachedRouteHash == routeHash &&
          _osmCachedPolyline != null &&
          _osmCachedRouteTime != null &&
          DateTime.now().difference(_osmCachedRouteTime!) < cachedRouteTTL) {
        if (polyline.isEmpty) {
          polyline.value = List.from(_osmCachedPolyline!);
        }
      } else {
        await getRoute(origin, destination);
        _osmCachedRouteHash = routeHash;
        _osmCachedRouteTime = DateTime.now();
        _osmCachedPolyline = List.from(polyline);
      }

      _lastOsmRouteFetch = DateTime.now();

      if (DateTime.now().difference(_lastCameraMove) > cameraThrottle) {
        _lastCameraMove = DateTime.now();
        osmMapController.move(driverLatLng, osmMapController.camera.zoom);
      }
    } catch (e, s) {
      developer.log("getOSMDirection error", error: e, stackTrace: s);
    }
  }

  void _updateOSMDriverMarker(LatLng driverLatLng) {
    final osmDriver =
        latlang.LatLng(driverLatLng.latitude, driverLatLng.longitude);
    _setOSMMarker(
      key: const ValueKey('driver'),
      point: osmDriver,
      size: 50,
      child: Image.asset("assets/icons/ic_bike.png"),
    );
    if (DateTime.now().difference(_lastCameraMove) > cameraThrottle) {
      _lastCameraMove = DateTime.now();
      osmMapController.move(osmDriver, osmMapController.camera.zoom);
    }
  }

  void _updateMarkers(latlang.LatLng driver, latlang.LatLng restaurant,
      latlang.LatLng customer) {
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
      osmMarkers.removeWhere((m) => m.key == const ValueKey('restaurant'));
    }

    if (orderModel.value.orderStatus == OrderStatus.driverAssigned ||
        orderModel.value.orderStatus == OrderStatus.driverPickup) {
      _setOSMMarker(
        key: const ValueKey('customer'),
        point: customer,
        child: Image.asset("assets/icons/ic_customer.png"),
      );
    } else {
      osmMarkers.removeWhere((m) => m.key == const ValueKey('customer'));
    }
  }

  void _setOSMMarker(
      {required ValueKey key,
      required latlang.LatLng point,
      required Widget child,
      double size = 30}) {
    final index = osmMarkers.indexWhere((m) => m.key == key);
    final marker = osmMap.Marker(
        key: key, point: point, width: size, height: size, child: child);
    if (index == -1) {
      osmMarkers.add(marker);
    } else {
      osmMarkers[index] = marker;
    }
  }

  RxList<latlang.LatLng> polyline = <latlang.LatLng>[].obs;

  Future<void> getRoute(latlang.LatLng start, latlang.LatLng end) async {
    try {
      final url = Uri.parse(
        'http://router.project-osrm.org/route/v1/driving/'
        '${start.longitude},${start.latitude};'
        '${end.longitude},${end.latitude}?geometries=geojson',
      );

      final response = await http.get(url);

      if (response.statusCode != 200) return;

      final data = json.decode(response.body);
      final coords = data['routes'][0]['geometry']['coordinates'];

      final points = coords
          .map<latlang.LatLng>((c) => latlang.LatLng(c[1], c[0]))
          .toList();

      if (points.length < 2) {
        polyline.clear();
        polyline.refresh();
        return;
      }
      polyline.value = List.from(points);
      polyline.refresh();
      update();
    } catch (e) {
      developer.log("getRoute error: $e");
      polyline.clear();
    }
  }

  // -------------------- Smoothing helpers (RDP + densify) --------------------
  double _perpendicularDistanceMeters(LatLng p, LatLng a, LatLng b) {
    if (a.latitude == b.latitude && a.longitude == b.longitude) {
      return _calculateDistanceMeters(
          p.latitude, p.longitude, a.latitude, a.longitude);
    }

    final double A = p.latitude - a.latitude;
    final double B = p.longitude - a.longitude;
    final double C = b.latitude - a.latitude;
    final double D = b.longitude - a.longitude;

    final double dot = A * C + B * D;
    final double lenSq = C * C + D * D;
    final double param = lenSq != 0 ? (dot / lenSq) : -1.0;

    double xx, yy;

    if (param < 0) {
      xx = a.latitude;
      yy = a.longitude;
    } else if (param > 1) {
      xx = b.latitude;
      yy = b.longitude;
    } else {
      xx = a.latitude + param * C;
      yy = a.longitude + param * D;
    }

    return _calculateDistanceMeters(p.latitude, p.longitude, xx, yy);
  }

  List<LatLng> _rdpSimplify(List<LatLng> points, double epsilonMeters) {
    if (points.length < 3) return points;

    int index = -1;
    double maxDist = 0.0;

    for (int i = 1; i < points.length - 1; i++) {
      final d =
          _perpendicularDistanceMeters(points[i], points.first, points.last);
      if (d > maxDist) {
        index = i;
        maxDist = d;
      }
    }

    if (maxDist > epsilonMeters) {
      final List<LatLng> res1 =
          _rdpSimplify(points.sublist(0, index + 1), epsilonMeters);
      final List<LatLng> res2 =
          _rdpSimplify(points.sublist(index, points.length), epsilonMeters);
      return [...res1.sublist(0, res1.length - 1), ...res2];
    } else {
      return [points.first, points.last];
    }
  }

  List<LatLng> _densify(List<LatLng> points, double maxSegmentLengthMeters) {
    if (points.length < 2) return points;
    final List<LatLng> out = [];

    for (int i = 0; i < points.length - 1; i++) {
      final a = points[i];
      final b = points[i + 1];
      out.add(a);
      final dist = _calculateDistanceMeters(
          a.latitude, a.longitude, b.latitude, b.longitude);
      if (dist > maxSegmentLengthMeters) {
        final int steps = (dist / maxSegmentLengthMeters).ceil();
        for (int s = 1; s < steps; s++) {
          final double t = s / steps;
          final double lat = a.latitude + (b.latitude - a.latitude) * t;
          final double lng = a.longitude + (b.longitude - a.longitude) * t;
          out.add(LatLng(lat, lng));
        }
      }
    }
    out.add(points.last);
    return out;
  }

  // -------------------- Utilities --------------------

  double _calculateDistanceMeters(
      double lat1, double lon1, double lat2, double lon2) {
    const double R = 6371000;
    final double dLat = _deg2rad(lat2 - lat1);
    final double dLon = _deg2rad(lon2 - lon1);
    final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_deg2rad(lat1)) *
            math.cos(_deg2rad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return R * c;
  }

  double _calculateZoomForRoute(LatLng center) {
    if (_activeGoogleRoutePoints.length < 2) return 16.0;
    final first = _activeGoogleRoutePoints.first;
    final last = _activeGoogleRoutePoints.last;
    final dist = _calculateDistanceMeters(
        first.latitude, first.longitude, last.latitude, last.longitude);

    if (dist > 50000) return 8.5;
    if (dist > 20000) return 10.5;
    if (dist > 10000) return 11.5;
    if (dist > 5000) return 12.5;
    if (dist > 2000) return 13.5;
    if (dist > 1000) return 14.5;
    if (dist > 500) return 15.5;
    return 16.5;
  }

  // -------------------- Timers & payments --------------------

  // Per-order timers for stacked orders
  final RxMap<String, int> stackedTimers = <String, int>{}.obs;
  final Map<String, Timer> _stackedTimerInstances = {};

  void startStackedTimer(String orderId, OrderModel order) {
    if (_stackedTimerInstances.containsKey(orderId)) return;

    int totalSeconds = int.tryParse(Constant.secondsForOrderCancel) ?? 180;

    final assignedAt = order.assignedAt;
    if (assignedAt != null) {
      final elapsed = DateTime.now().difference(assignedAt.toDate()).inSeconds;
      final remaining = totalSeconds - elapsed;
      stackedTimers[orderId] = remaining > 0 ? remaining : 0;
    } else {
      stackedTimers[orderId] = totalSeconds;
    }

    if (stackedTimers[orderId]! <= 0) {
      autoRejectAssignedOrder(orderId);
      return;
    }

    _stackedTimerInstances[orderId] =
        Timer.periodic(const Duration(seconds: 1), (t) {
      final current = stackedTimers[orderId] ?? 0;
      if (current <= 0) {
        t.cancel();
        _stackedTimerInstances.remove(orderId);
        stackedTimers.remove(orderId);
        autoRejectAssignedOrder(orderId);
      } else {
        stackedTimers[orderId] = current - 1;
      }
    });
  }

  void stopStackedTimer(String orderId) {
    _stackedTimerInstances[orderId]?.cancel();
    _stackedTimerInstances.remove(orderId);
    stackedTimers.remove(orderId);
  }

  void stopAllStackedTimers() {
    for (final t in _stackedTimerInstances.values) {
      t.cancel();
    }
    _stackedTimerInstances.clear();
    stackedTimers.clear();
  }

  void startSecondsTimer(int seconds, String orderId) {
    remainingSeconds.value = seconds;
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (remainingSeconds.value <= 1) {
        t.cancel();
        stopTimer();
        if (driverUserModel.value.vendorId != null &&
            driverUserModel.value.vendorId!.isNotEmpty)
          autoRejectAssignedOrder(orderId);
      } else {
        remainingSeconds.value--;
      }
    });
  }

  void timerForAssignedOrder(String orderId) {
    if (_activeTimerOrderId == orderId) return;
    _activeTimerOrderId = orderId;

    int totalSeconds = int.tryParse(Constant.secondsForOrderCancel) ?? 180;

    final assignedAt = orderModel.value.assignedAt;
    if (assignedAt != null) {
      final elapsed = DateTime.now().difference(assignedAt.toDate()).inSeconds;
      final remaining = totalSeconds - elapsed;
      remainingSeconds.value = remaining > 0 ? remaining : 0;
    } else {
      remainingSeconds.value = totalSeconds;
    }

    timer?.cancel();
    if (remainingSeconds.value <= 0) {
      autoRejectAssignedOrder(orderId);
      return;
    }
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (remainingSeconds.value <= 0) {
        t.cancel();
        autoRejectAssignedOrder(orderId);
      } else {
        remainingSeconds.value--;
      }
    });
  }

  void stopTimer() {
    timer?.cancel();
    timer = null;
    remainingSeconds.value = 0;
    _activeTimerOrderId = null;
  }

  String formatSeconds(int seconds) {
    try {
      final minutes = (seconds ~/ 60).toString();
      final secs = (seconds % 60).toString().padLeft(2, '0');
      return "$minutes:$secs";
    } catch (e, stack) {
      developer.log("Error in formatSeconds", error: e, stackTrace: stack);
      return "00:00";
    }
  }

  Future<void> autoRejectAssignedOrder(String orderId) async {
    try {
      final orderDoc = await FireStoreUtils.fireStore
          .collection(CollectionName.orders)
          .doc(orderId)
          .get();
      if (!orderDoc.exists) return;
      final order = OrderModel.fromJson(orderDoc.data()!);
      if (order.driverId != FireStoreUtils.getCurrentUid()) return;

      // Server-authoritative rejection: the driver_reject transition clears
      // the assignment, records the rejection and updates the driver's
      // active order list atomically. No direct order or driver writes.
      order.orderStatus = OrderStatus.driverRejected;
      await FireStoreUtils.updateOrder(
        order,
        reason: 'Assignment not accepted in time (auto-reject)',
      );

      _removeOrderAndSwitchNext(orderId);
      updateCurrentLocation();
    } catch (e, stack) {
      developer.log("Error in autoRejectAssignedOrder",
          error: e, stackTrace: stack);
    }
  }

  Future<bool> deleteUserAccount() async {
    if (Constant.driverUserModel?.activeOrderIds?.isNotEmpty ?? false) {
      ShowToastDialog.showToast(
          "Finish or reject active orders before deleting your account.".tr);
      return false;
    }
    return FireStoreUtils.deleteDriverAccount();
  }

  // -------------------- Switch active order --------------------
  void switchToOrder(String orderId) {
    final order = activeOrders.firstWhereOrNull((o) => o.id == orderId);
    if (order == null) return;

    orderModel.value = order;

    if (restaurantDataMap.containsKey(orderId)) {
      restaurantModel.value = restaurantDataMap[orderId]!;
    }
    if (customerDataMap.containsKey(orderId)) {
      customerModel.value = customerDataMap[orderId]!;
    }
    if (ownerDataMap.containsKey(orderId)) {
      ownerModel.value = ownerDataMap[orderId]!;
    }

    // Force reroute for the new active order
    _activeGoogleRoutePoints.clear();
    polyLines.clear();
    polyline.clear();
    markers.clear();
    osmMarkers.clear();
    _lastNearestIndex = 0;
    _isRouteReady = false;
    _cachedRouteHash = null;
    _cachedPolylineCoordinates = null;
    _osmCachedRouteHash = null;
    _osmCachedPolyline = null;
    _listeningOrderId = null;
    _lastOrderStatus = null;

    update();

    // Immediately rebuild route + markers for the switched order
    _rebuildRouteForCurrentOrder();
  }

  Future<void> _rebuildRouteForCurrentOrder() async {
    try {
      if (orderModel.value.id == null || orderModel.value.id!.isEmpty) return;
      // Pending orders don't need a route — driver hasn't accepted yet
      if (orderModel.value.orderStatus == OrderStatus.orderPending) return;
      if (Constant.selectedMap == "Google Map") {
        await getDirections(forceReroute: true);
      } else {
        await getOSMDirection(forceReroute: true);
      }
    } catch (e) {
      developer.log("Error rebuilding route after order switch", error: e);
    }
  }

  // -------------------- Accept stacked order --------------------
  Future<void> acceptStackedOrder(OrderModel order) async {
    try {
      ShowToastDialog.showLoader("Please Wait..".tr);
      stopStackedTimer(order.id.toString());

      order.orderStatus = OrderStatus.driverAccepted;
      await FireStoreUtils.updateOrder(order);

      await Constant.updateEtaFromDriverLocation(
        driverId: FireStoreUtils.getCurrentUid(),
        driverLat: driverUserModel.value.location!.latitude ?? 0.0,
        driverLng: driverUserModel.value.location!.longitude ?? 0.0,
      );

      final customer = customerDataMap[order.id];
      if (customer != null) {
        SendNotification.sendOneNotification(
          isPayment: order.paymentStatus ?? false,
          isSaveNotification: true,
          token: customer.fcmToken.toString(),
          title: 'Driver Accept the Order 🏍️📦️'.tr,
          body:
              'Order #${order.id.toString().substring(0, 4)} Accepted by Driver.',
          payload: {
            "orderId": order.id,
            "senderId": FireStoreUtils.getCurrentUid(),
            "customerId": customer.id.toString(),
            'type': 'order',
            'userType': Constant.user,
          },
          isNewOrder: false,
        );
      }

      final owner = ownerDataMap[order.id];
      if (owner != null) {
        SendNotification.sendOneNotification(
          isPayment: order.paymentStatus ?? false,
          isSaveNotification: true,
          token: owner.fcmToken.toString(),
          title: 'Driver Accept the Order 🏍️📦️'.tr,
          body:
              'Order #${order.id.toString().substring(0, 4)} Accepted by Driver.',
          payload: {
            "orderId": order.id,
            "senderId": FireStoreUtils.getCurrentUid(),
            "ownerId": owner.id,
            'type': 'order',
            'userType': Constant.restaurant,
          },
          isNewOrder: false,
        );
      }

      ShowToastDialog.closeLoader();
      update();
    } catch (e, stack) {
      ShowToastDialog.closeLoader();
      developer.log("Error in acceptStackedOrder", error: e, stackTrace: stack);
    }
  }

  // -------------------- UI: Reject bottom sheet --------------------
  StatefulBuilder rejectOrderBottomSheet(
      BuildContext context,
      HomeScreenController controller,
      DarkThemeProvider themeChange,
      OrderModel bookingModel) {
    return StatefulBuilder(
      builder: (context, setState) {
        return SizedBox(
          height: ScreenSize.height(75, context),
          width: ScreenSize.height(100, context),
          child: Obx(
            () => SingleChildScrollView(
              reverse: true,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        margin: EdgeInsets.only(top: 20),
                        width: 72,
                        height: 8,
                        decoration: BoxDecoration(
                            color: AppThemeData.grey400,
                            borderRadius: BorderRadius.circular(100)),
                      ),
                    ),
                    spaceH(height: 20),
                    TextCustom(
                        title: "Reject Order".tr,
                        fontSize: 20,
                        fontWeight: FontWeight.w700),
                    TextCustom(
                        title: "Choose a reason for Reject your order.".tr,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: AppThemeData.grey600),
                    spaceH(height: 24),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: controller.rejectOrderList.length,
                      itemBuilder: (context, index) {
                        return Obx(
                          () => RadioListTile(
                            value: controller.rejectOrderList[index],
                            groupValue:
                                controller.selectedRejectOrderReason.value,
                            controlAffinity: ListTileControlAffinity.trailing,
                            contentPadding: EdgeInsets.zero,
                            activeColor: AppThemeData.primary300,
                            title: TextCustom(
                              title:
                                  controller.rejectOrderList[index].toString(),
                              color: themeChange.isDarkTheme()
                                  ? AppThemeData.primaryWhite
                                  : AppThemeData.primaryBlack,
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              fontFamily: FontFamily.regular,
                              textAlign: TextAlign.start,
                              maxLine: 2,
                            ),
                            onChanged: (value) {
                              controller.selectedRejectOrderReason.value =
                                  value!;
                              controller
                                  .otherRejectReasonController.value.text = '';
                            },
                          ),
                        );
                      },
                    ),
                    RadioListTile(
                      value: "Other Reason".tr,
                      groupValue: controller.selectedRejectOrderReason.value,
                      controlAffinity: ListTileControlAffinity.trailing,
                      contentPadding: EdgeInsets.zero,
                      activeColor: AppThemeData.primary300,
                      title: TextCustom(
                        title: "Other Reason".tr,
                        color: themeChange.isDarkTheme()
                            ? AppThemeData.primaryWhite
                            : AppThemeData.primaryBlack,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        fontFamily: FontFamily.regular,
                        textAlign: TextAlign.start,
                      ),
                      onChanged: (value) =>
                          controller.selectedRejectOrderReason.value = value!,
                    ),
                    if (controller.selectedRejectOrderReason.value ==
                        "Other Reason".tr)
                      TextFieldWidget(
                        title: "Enter other reason".tr,
                        hintText: "Enter other reason".tr,
                        validator: (value) => value != null && value.isNotEmpty
                            ? null
                            : "This field required".tr,
                        controller:
                            controller.otherRejectReasonController.value,
                        onPress: () {},
                      ),
                    spaceH(height: 54),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: RoundShapeButton(
                            size: Size(173, ScreenSize.height(6, context)),
                            title: "Keep order".tr,
                            buttonColor: themeChange.isDarkTheme()
                                ? AppThemeData.grey200
                                : AppThemeData.grey200,
                            buttonTextColor: themeChange.isDarkTheme()
                                ? AppThemeData.grey500
                                : AppThemeData.grey500,
                            onTap: () => Navigator.pop(context),
                          ),
                        ),
                        spaceW(width: 10),
                        Expanded(
                          child: RoundShapeButton(
                            size: Size(173, ScreenSize.height(6, context)),
                            title: "Reject order".tr,
                            buttonColor: AppThemeData.primary300,
                            buttonTextColor: AppThemeData.primaryWhite,
                            onTap: () async {
                              if (controller.selectedRejectOrderReason.value ==
                                  '') {
                                return ShowToastDialog.showToast(
                                    "Select Reject order reason".tr);
                              }
                              if (controller.selectedRejectOrderReason.value ==
                                      'Other Reason' &&
                                  controller
                                      .otherRejectReasonController.value.text
                                      .trim()
                                      .isEmpty) {
                                return ShowToastDialog.showToast(
                                    "Enter Reject order reason".tr);
                              }

                              final reason = controller
                                          .selectedRejectOrderReason.value ==
                                      'Other Reason'
                                  ? controller
                                      .otherRejectReasonController.value.text
                                      .trim()
                                  : controller.selectedRejectOrderReason.value;
                              bookingModel.orderStatus =
                                  OrderStatus.driverRejected;
                              ShowToastDialog.showLoader("Please Wait..".tr);
                              final rejected = await FireStoreUtils.updateOrder(
                                  bookingModel,
                                  reason: reason);
                              ShowToastDialog.closeLoader();
                              if (!rejected) {
                                ShowToastDialog.showToast(
                                    "Could not reject this order. Refresh and try again."
                                        .tr);
                                return;
                              }
                              Get.offAll(() => RejectOrderView());
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> restaurantAndCustomerData(
      String restaurantID, String customerUserID) async {
    try {
      isRestaurantDataLoading.value = true;
      final restaurant = await FireStoreUtils.getRestaurant(restaurantID);
      final customer = await FireStoreUtils.getCustomerUserData(customerUserID);

      if (restaurant != null && customer != null) {
        restaurantModel.value = restaurant;
        customerModel.value = customer;

        final owner =
            await FireStoreUtils.getOwnerProfile(restaurant.ownerId.toString());
        if (owner != null) ownerModel.value = owner;

        final reasons = await FireStoreUtils.getRejectOrderReason();
        rejectOrderList.value = reasons;
      } else {
        ShowToastDialog.showToast(
            "Failed to load restaurant or customer data.".tr);
      }
    } catch (e, stack) {
      developer.log("Error in restaurantAndCustomerData",
          error: e, stackTrace: stack);
    } finally {
      isRestaurantDataLoading.value = false;
      update();
    }
  }

  RxDouble restaurantTaxAmount = 0.0.obs;
  RxDouble packagingTaxAmount = 0.0.obs;
  RxDouble deliveryTaxAmount = 0.0.obs;

  double getTotalTax() {
    restaurantTaxAmount.value = 0.0;
    packagingTaxAmount.value = 0.0;
    deliveryTaxAmount.value = 0.0;

    // Product tax — new orders have a synthetic entry in taxList; legacy
    // product_wise orders have taxList = null but carry per-item taxes on
    // each cart item. Walk those as a fallback so the driver's displayed
    // total matches what the customer actually paid.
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

// ignore_for_file: depend_on_referenced_packages, deprecated_member_use

import 'dart:async';
import 'dart:developer' as developer;
import 'dart:math' as math;
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:customer/app/models/order_model.dart';
import 'package:customer/app/models/driver_user_model.dart';
import 'package:customer/app/models/location_lat_lng.dart';
import 'package:customer/app/models/owner_model.dart';
import 'package:customer/app/models/vendor_model.dart';
import 'package:customer/constant/collection_name.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/order_status.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:customer/utils/polyline_decoder.dart';
import 'package:customer/services/wallet_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class TrackOrderController extends GetxController {
  /// -------------------- STATE --------------------
  RxBool isLoading = true.obs;
  Rx<OrderModel> orderModel = OrderModel().obs;
  Rx<DriverUserModel> driverUserModel = DriverUserModel().obs;
  Rx<VendorModel> restaurantModel = VendorModel().obs;
  Rx<OwnerModel> ownerModel = OwnerModel().obs;

  GoogleMapController? mapController;

  /// -------------------- MAP --------------------
  BitmapDescriptor? dropIcon;
  BitmapDescriptor? bikeIcon;
  BitmapDescriptor? customerIcon;

  RxMap<String, Marker> markers = <String, Marker>{}.obs;
  RxMap<PolylineId, Polyline> polyLines = <PolylineId, Polyline>{}.obs;

  List<LatLng> _activeRoutePoints = [];

  /// -------------------- ROUTE OPTIMIZATION --------------------
  DateTime _lastRerouteTime = DateTime.fromMillisecondsSinceEpoch(0);
  final Duration rerouteCooldown = const Duration(minutes: 2);
  final double deviationDistance = 120;

  /// Marker animation
  int _markerAnimId = 0;
  LatLng? _lastDriverPos;

  /// ETA
  RxString estimatedDeliveryTiming = "".obs;
  Timer? estimateDeliveryTimer;

  ///Cancel Order
  RxInt selectedIndex = 0.obs;
  List<dynamic> cancelReason = Constant.cancellationReason;
  Rx<TextEditingController> otherReasonController = TextEditingController().obs;

  final Duration minDirectionGap = const Duration(seconds: 40);

  String? _cachedRouteHash;
  DateTime? _cachedRouteTime;
  List<LatLng>? _cachedPolylineCoordinates;
  final Duration cachedRouteTTL = const Duration(minutes: 20);

  DateTime _lastCameraFollow = DateTime.fromMillisecondsSinceEpoch(0);
  final Duration cameraFollowThrottle = const Duration(milliseconds: 200);

  @override
  void onInit() {
    _init();
    super.onInit();
  }

  Future<void> _init() async {
    await addMarkerSetup();
    getArguments();
  }

  StreamSubscription<DocumentSnapshot>? _bookingSub;
  StreamSubscription<DocumentSnapshot>? _driverSub;

  String? _lastBookingStatus;

  Future<void> getArguments() async {
    try {
      final args = Get.arguments;
      if (args == null) return;

      orderModel.value = args["bookingModel"];
      if (orderModel.value.id == null) return;

      await getRestaurantAndOwnerData(orderModel.value.vendorId!);

      _bookingSub?.cancel();
      _bookingSub = FirebaseFirestore.instance.collection(CollectionName.orders).doc(orderModel.value.id).snapshots().listen((bookingSnap) {
        if (!bookingSnap.exists) return;

        orderModel.value = OrderModel.fromJson(bookingSnap.data()!);

        // ---------- STATUS CHANGE HANDLING ----------
        final bool statusChanged = _lastBookingStatus != orderModel.value.orderStatus;

        if (statusChanged) {
          _lastBookingStatus = orderModel.value.orderStatus;

          _activeGoogleRoutePoints.clear();
          polyLines.clear();
          update();
        }

        if (orderModel.value.orderStatus == OrderStatus.orderComplete) {
          _driverSub?.cancel();
          Get.back();
          return;
        }

        final driverId = orderModel.value.driverId;
        if (driverId == null || driverId.isEmpty) return;

        _driverSub?.cancel();
        _driverSub = FirebaseFirestore.instance.collection(CollectionName.driver).doc(driverId).snapshots().listen(_onDriverUpdate);
        // 🚀 FORCE FIRST ROUTE BUILD (fix: polyline not visible on first load)
      });
      isLoading.value = false;
    } catch (e, stack) {
      developer.log("getArguments error", error: e, stackTrace: stack);
      isLoading.value = false;
    }
  }

  Future<void> _onDriverUpdate(DocumentSnapshot driverSnap) async {
    if (!driverSnap.exists) return;

    driverUserModel.value = DriverUserModel.fromJson(driverSnap.data() as Map<String, dynamic>);

    final loc = driverUserModel.value.location;
    if (loc == null) return;

    final driverLatLng = LatLng(loc.latitude!, loc.longitude!);

    // ✅ ALWAYS update marker first
    updateGoogleDriverMarker(driverLatLng);

    // 🚨 IMPORTANT — ALWAYS attempt trim when route exists
    if (_isRouteReady && _activeGoogleRoutePoints.length > 2) {
      trimGooglePolylineByDriver(driverLatLng);
    }

    // ✅ build first route only once
    if (_activeGoogleRoutePoints.isEmpty) {
      await getDirections(forceReroute: true);
    }
  }

  bool hasDriverMovedSignificantly(LatLng newPos) {
    if (_lastDriverPos == null) return true;

    final dist = calculateDistanceMeters(
      _lastDriverPos!.latitude,
      _lastDriverPos!.longitude,
      newPos.latitude,
      newPos.longitude,
    );

    return dist > 25; // ✅ ignore GPS jitter
  }

  Future<void> getRestaurantAndOwnerData(String restaurantID) async {
    try {
      restaurantModel.value = (await FireStoreUtils.getRestaurant(restaurantID))!;
      final owner = await FireStoreUtils.getOwnerProfile(restaurantModel.value.ownerId.toString());
      if (owner != null) {
        ownerModel.value = owner;
      }
    } catch (e, stack) {
      developer.log(
        'Error getting restaurant and owner data: ',
        error: e,
        stackTrace: stack,
      );
    }
  }

  // -------------------- DIRECTIONS --------------------
  bool _isFetchingRoute = false;
  bool _isRouteReady = false;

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
      if (!forceReroute && _cachedRouteTime != null && DateTime.now().difference(_cachedRouteTime!) < const Duration(minutes: 3)) {
        if (_cachedPolylineCoordinates != null && _cachedPolylineCoordinates!.isNotEmpty) {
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
          origin = PointLatLng(restaurantLoc.latitude!, restaurantLoc.longitude!);
          destination = PointLatLng(customerLoc.latitude!, customerLoc.longitude!);
          break;

        case OrderStatus.driverAccepted:
        case OrderStatus.orderOnReady:
          origin = PointLatLng(driverLoc.latitude!, driverLoc.longitude!);
          destination = PointLatLng(restaurantLoc.latitude!, restaurantLoc.longitude!);
          break;

        case OrderStatus.driverPickup:
          origin = PointLatLng(driverLoc.latitude!, driverLoc.longitude!);
          destination = PointLatLng(customerLoc.latitude!, customerLoc.longitude!);
          break;

        default:
          return;
      }

      String round6(double v) => v.toStringAsFixed(4);

      final routeHash = '${round6(origin.latitude)},${round6(origin.longitude)}-'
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

      final polylineCoordinates = await Constant.fetchOsmRoute(origin, destination, forceReroute, waypoints: []);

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
      color: AppThemeData.orange300,
      width: 5,
      geodesic: true,
      points: List<LatLng>.from(polylineCoordinates),
    );

    update();
  }

  int _lastNearestIndex = 0;

  static const double _rerouteThreshold = 70;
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
    if (_activeGoogleRoutePoints.isEmpty || nearestIndex >= _activeGoogleRoutePoints.length) {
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
      if (DateTime.now().difference(_lastRerouteTime) > const Duration(seconds: 25)) {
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

  double calculateDistanceMeters(double lat1, double lon1, double lat2, double lon2) {
    const double R = 6371000; // meters
    final dLat = _deg2rad(lat2 - lat1);
    final dLon = _deg2rad(lon2 - lon1);

    final a = sin(dLat / 2) * sin(dLat / 2) + cos(_deg2rad(lat1)) * cos(_deg2rad(lat2)) * sin(dLon / 2) * sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  void _updateGoogleMarkers(LocationLatLng restaurantLoc, LocationLatLng customerLoc, LocationLatLng driverLoc) {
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
        orderModel.value.orderStatus == OrderStatus.driverPickup ||
        orderModel.value.orderStatus == OrderStatus.orderPending) {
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
        anchor: const Offset(0.5, 0.5),
      );
      _lastDriverPos = pos;
      update();
    } else {
      final distance = _calculateDistanceMeters(from.latitude, from.longitude, pos.latitude, pos.longitude);
      if (distance < 2.0) {
        markers['driver'] = Marker(markerId: const MarkerId('driver'), position: pos, icon: bikeIcon ?? BitmapDescriptor.defaultMarker, anchor: const Offset(0.5, 0.5));
        _lastDriverPos = pos;
        update();
      } else {
        _animateDriverMarker(from, pos, steps: (distance > 50 ? 20 : 8), duration: const Duration(milliseconds: 600));
      }
    }

    if (DateTime.now().difference(_lastCameraFollow) > cameraFollowThrottle) {
      _lastCameraFollow = DateTime.now();
      final zoom = _calculateZoomForRoute(pos);
      mapController?.animateCamera(CameraUpdate.newLatLngZoom(pos, zoom));
    }
  }

  Future<void> _animateDriverMarker(LatLng from, LatLng to, {int steps = 8, Duration duration = const Duration(milliseconds: 600)}) async {
    _markerAnimId++;
    final int animId = _markerAnimId;
    final double latStep = (to.latitude - from.latitude) / steps;
    final double lngStep = (to.longitude - from.longitude) / steps;
    final int stepDelay = (duration.inMilliseconds / steps).round();

    for (int i = 1; i <= steps; i++) {
      if (animId != _markerAnimId) return;
      final LatLng pos = LatLng(from.latitude + latStep * i, from.longitude + lngStep * i);
      markers['driver'] = Marker(markerId: const MarkerId('driver'), position: pos, icon: bikeIcon ?? BitmapDescriptor.defaultMarker, anchor: const Offset(0.5, 0.5));
      update();
      await Future.delayed(Duration(milliseconds: stepDelay));
    }

    _lastDriverPos = to;
  }

  double _calculateZoomForRoute(LatLng center) {
    if (_activeRoutePoints.length < 2) return 16.0;
    final first = _activeRoutePoints.first;
    final last = _activeRoutePoints.last;
    final dist = _calculateDistanceMeters(first.latitude, first.longitude, last.latitude, last.longitude);

    if (dist > 50000) return 8.5;
    if (dist > 20000) return 10.5;
    if (dist > 10000) return 11.5;
    if (dist > 5000) return 12.5;
    if (dist > 2000) return 13.5;
    if (dist > 1000) return 14.5;
    if (dist > 500) return 15.5;
    return 16.5;
  }

  // -------------------- Smoothing helpers (RDP + densify) --------------------
  double _perpendicularDistanceMeters(LatLng p, LatLng a, LatLng b) {
    if (a.latitude == b.latitude && a.longitude == b.longitude) {
      return _calculateDistanceMeters(p.latitude, p.longitude, a.latitude, a.longitude);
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
      final d = _perpendicularDistanceMeters(points[i], points.first, points.last);
      if (d > maxDist) {
        index = i;
        maxDist = d;
      }
    }

    if (maxDist > epsilonMeters) {
      final List<LatLng> res1 = _rdpSimplify(points.sublist(0, index + 1), epsilonMeters);
      final List<LatLng> res2 = _rdpSimplify(points.sublist(index, points.length), epsilonMeters);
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
      final dist = _calculateDistanceMeters(a.latitude, a.longitude, b.latitude, b.longitude);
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

  double _calculateDistanceMeters(double lat1, double lon1, double lat2, double lon2) {
    const double R = 6371000;
    final double dLat = _deg2rad(lat2 - lat1);
    final double dLon = _deg2rad(lon2 - lon1);
    final double a = math.sin(dLat / 2) * math.sin(dLat / 2) + math.cos(_deg2rad(lat1)) * math.cos(_deg2rad(lat2)) * math.sin(dLon / 2) * math.sin(dLon / 2);
    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    final double d = R * c;
    return d;
  }

  Future<void> addMarkerSetup() async {
    try {
      final Uint8List dropUint8List = await Constant().getBytesFromAsset('assets/icons/ic_drop_in_map.png', 80);
      final Uint8List bikeUint8List = await Constant().getBytesFromAsset('assets/icons/ic_bike.png', 80);
      final Uint8List customerUint8List = await Constant().getBytesFromAsset('assets/icons/ic_customer.png', 80);

      dropIcon = BitmapDescriptor.fromBytes(dropUint8List);
      bikeIcon = BitmapDescriptor.fromBytes(bikeUint8List);
      customerIcon = BitmapDescriptor.fromBytes(customerUint8List);
    } catch (e, stack) {
      developer.log("Error in addMarkerSetup", error: e, stackTrace: stack);
      ShowToastDialog.showToast("${"Failed to load marker icons:".tr} $e");
    }
  }

  Future<void> updateCameraLocation(LatLng source, GoogleMapController? mapController) async {
    if (mapController == null) return;
    try {
      await mapController.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(driverUserModel.value.location!.latitude ?? 0.0, driverUserModel.value.location!.longitude ?? 0.0),
            zoom: 16,
            bearing: double.parse('${driverUserModel.value.rotation ?? '0.0'}'),
          ),
        ),
      );
    } catch (e) {
      if (kDebugMode) {
        print("updateCameraLocation error: $e");
      }
    }
  }

  void onOrderUpdated() {
    if (orderModel.value.orderStatus == OrderStatus.orderComplete) {
      polyLines.clear();
    }

    updateEstimateDeliveryValues();

    final estimatedDelivery = orderModel.value.estimatedDeliveryTime?.estimatedDeliveryAt;
    if (estimatedDelivery != null) {
      startEstimateDeliveryTimer();
    } else {
      stopEstimateDeliveryTimer();
    }
  }

  void startEstimateDeliveryTimer() {
    if (estimateDeliveryTimer != null && estimateDeliveryTimer!.isActive) return;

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
          estimatedDeliveryTiming.value = 'late_minutes'.trParams({'minutes': lateMinutes.toString()});
        }
      } else if (diff.inMinutes < 1) {
        final arrivesAt = Constant.timestampToTime12Hour(Timestamp.fromDate(estimatedAt));
        estimatedDeliveryTiming.value = "arrives_at".trParams({'difference': diff.inSeconds.toString(), 'arrives_at': arrivesAt});
      } else {
        final mins = diff.inMinutes;
        final arrivesAt = Constant.timestampToTime12Hour(Timestamp.fromDate(estimatedAt));
        estimatedDeliveryTiming.value = "arrives_min".trParams({'minutes': mins.toString(), 'arrives_at': arrivesAt});
      }
    } else if (totalMin > 0) {
      estimatedDeliveryTiming.value = "total_min".trParams({'minute': totalMin.toString()});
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

  Future<bool> cancelBooking(OrderModel bookingModels) async {
    try {
      final reason = cancelReason[selectedIndex.value] != "Other"
          ? cancelReason[selectedIndex.value].toString()
          : "${cancelReason[selectedIndex.value].toString()} : ${otherReasonController.value.text}";
      await WalletService().transitionOrder(
        orderId: bookingModels.id!,
        action: 'customer_cancel',
        idempotencyKey: 'customer_cancel_${bookingModels.id}',
        reason: reason,
      );
      bookingModels
        ..orderStatus = OrderStatus.orderCancel
        ..customerStatus = 'cancelled'
        ..cancelledBy = FireStoreUtils.getCurrentUid()
        ..cancelledReason = reason;
      return true;
    } catch (e, stack) {
      developer.log(
        'Error cancelling booking: ',
        error: e,
        stackTrace: stack,
      );
      return false;
    }
  }

  @override
  void dispose() {
    if (_bookingSub != null) {
      _bookingSub!.cancel();
    }
    if (_driverSub != null) {
      _driverSub!.cancel();
    }

    super.dispose();
  }
}

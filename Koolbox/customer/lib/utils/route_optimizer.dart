import 'dart:math';
import 'package:customer/constant/constant.dart';
import 'package:customer/utils/polyline_decoder.dart';

class RouteOptimizer {
  static final double minDistanceMeters =
      double.parse(Constant.driverLocationUpdate);
  static const Duration minInterval = Duration(seconds: 20);

  PointLatLng? _lastOrigin;
  PointLatLng? _lastDestination;
  String? _lastStatus;
  DateTime _lastCall = DateTime.fromMillisecondsSinceEpoch(0);

  bool shouldCall({
    required PointLatLng origin,
    required PointLatLng destination,
    required String status,
  }) {
    final now = DateTime.now();

    // ⏱ Time throttle
    if (now.difference(_lastCall) < minInterval) return false;

    // 🔁 Order status changed
    if (_lastStatus != status) {
      _save(origin, destination, status);
      return true;
    }

    // 📍 Destination changed
    if (_lastDestination == null ||
        _distance(_lastDestination!, destination) > 30) {
      _save(origin, destination, status);
      return true;
    }

    // 🚗 Driver moved ≥ 100m
    if (_lastOrigin == null ||
        _distance(_lastOrigin!, origin) >= minDistanceMeters) {
      _save(origin, destination, status);
      return true;
    }

    return false;
  }

  void _save(PointLatLng o, PointLatLng d, String s) {
    _lastOrigin = o;
    _lastDestination = d;
    _lastStatus = s;
    _lastCall = DateTime.now();
  }

  double _distance(PointLatLng a, PointLatLng b) {
    const R = 6371000;
    final dLat = _deg(b.latitude - a.latitude);
    final dLon = _deg(b.longitude - a.longitude);
    final x = sin(dLat / 2) * sin(dLat / 2) +
        sin(dLon / 2) *
            sin(dLon / 2) *
            cos(_deg(a.latitude)) *
            cos(_deg(b.latitude));
    return R * 2 * atan2(sqrt(x), sqrt(1 - x));
  }

  double _deg(double d) => d * pi / 180;
}

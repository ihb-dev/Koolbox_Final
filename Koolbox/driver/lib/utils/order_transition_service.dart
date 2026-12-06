import 'package:cloud_functions/cloud_functions.dart';
import 'package:uuid/uuid.dart';

/// Executes order lifecycle transitions through the server-authoritative
/// `transitionOrder` callable (us-central1). The strict Firestore rules
/// deny all direct client writes to the `orders` collection; every
/// driver action flows through here with a fresh idempotency key so
/// duplicate or replayed requests can never double-apply a transition.
class OrderTransitionService {
  OrderTransitionService({FirebaseFunctions? functions})
      : _functions =
            functions ?? FirebaseFunctions.instanceFor(region: 'us-central1');

  static const Uuid _uuid = Uuid();

  final FirebaseFunctions _functions;

  Future<void> executeTransition({
    required String orderId,
    required String action,
    String? driverId,
    String? reason,
    String? failureReason,
    String? resolution,
    String? deliveryOtp,
  }) async {
    final callable = _functions.httpsCallable('transitionOrder');
    await callable.call<Map<String, dynamic>>({
      'orderId': orderId,
      'action': action,
      'idempotencyKey': _uuid.v4(),
      if (driverId != null && driverId.isNotEmpty) 'driverId': driverId,
      if (reason != null && reason.isNotEmpty) 'reason': reason,
      if (failureReason != null) 'failureReason': failureReason,
      if (resolution != null) 'resolution': resolution,
      if (deliveryOtp != null) 'deliveryOtp': deliveryOtp,
    });
  }
}

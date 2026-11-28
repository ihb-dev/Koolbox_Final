import 'package:cloud_functions/cloud_functions.dart';
import 'package:customer/functions/src/index.dart' as functions;

// ============================================================
// createOrder - Server-authoritative order creation
// Replaces direct Firestore setOrder() calls.
// All validation is performed server-side. Client must invoke this
// callable instead of writing orders directly.
//================================================================

/** Invokes the server-authoritative createOrder function.
 *  @param request The order creation request with full validation.
 *  @return Result with orderId on success, or error message.
 */
Future<FunctionResult> invokeCreateOrder(
  CreateOrderRequest request,
) async {
  try {
    final result = await functions.firebaseFunctions
        .httpsCallable('createOrder')
        .call(request.toMap());
    return FunctionResult.fromMap(result as Map<String, dynamic>);
  } catch (e) {
    return FunctionResult.error(
      'Failed to create order: ${e.toString()}',
    );
  }
}

/** Model for the createOrder callable result. */
class FunctionResult {
  final bool success;
  final String? orderId;
  final String? message;
  final String? error;

  FunctionResult({
    required this.success,
    this.orderId,
    this.message,
    this.error,
  });

  factory FunctionResult.fromMap(Map<String, dynamic> map) {
    return FunctionResult(
      success: map['success'] as bool?,
      orderId: map['orderId'] as String?,
      message: map['message'] as String?,
      error: map['error'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'success': success,
      if (orderId != null) 'orderId': orderId,
      if (message != null) 'message': message,
      if (error != null) 'error': error,
    };
  }
}
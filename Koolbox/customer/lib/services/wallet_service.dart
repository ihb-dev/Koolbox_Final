import 'package:cloud_functions/cloud_functions.dart';

class OrderCreationResult {
  const OrderCreationResult({
    required this.orderId,
    required this.totalAmount,
    required this.paymentState,
  });

  final String orderId;
  final String totalAmount;
  final String paymentState;
}

class WalletService {
  WalletService({FirebaseFunctions? functions})
      : _functions =
            functions ?? FirebaseFunctions.instanceFor(region: 'us-central1');

  final FirebaseFunctions _functions;

  Future<String> transfer({
    required String recipientId,
    required String amount,
    required String idempotencyKey,
  }) async {
    final amountMinor = _toMinorUnits(amount);
    final callable = _functions.httpsCallable('transferWallet');
    final result = await callable.call<Map<String, dynamic>>({
      'recipientId': recipientId.trim(),
      'amountMinor': amountMinor,
      'idempotencyKey': idempotencyKey,
    });

    final transactionId = result.data['transactionId'];
    if (transactionId is! String || transactionId.isEmpty) {
      throw StateError(
          'Wallet transfer response did not include a transaction ID.');
    }
    return transactionId;
  }

  Future<OrderCreationResult> createOrder({
    required String paymentType,
    required String idempotencyKey,
    required String deliveryType,
    required List<Map<String, dynamic>> items,
    required Map<String, dynamic>? customerAddress,
    required int tipMinor,
    required String? couponCode,
    required String? deliveryInstruction,
    required String? cookingInstruction,
  }) async {
    final callable = _functions.httpsCallable('createOrder');
    final result = await callable.call<Map<String, dynamic>>({
      'paymentType': paymentType,
      'idempotencyKey': idempotencyKey,
      'deliveryType': deliveryType,
      'items': items,
      'customerAddress': customerAddress,
      'tipMinor': tipMinor,
      'couponCode': couponCode,
      'deliveryInstruction': deliveryInstruction,
      'cookingInstruction': cookingInstruction,
    });
    final orderId = result.data['orderId'];
    final totalAmount = result.data['totalAmount'];
    final paymentState = result.data['paymentState'];
    if (orderId is! String || orderId.isEmpty) {
      throw StateError('Order response did not include an order ID.');
    }
    if (totalAmount is! String || paymentState is! String) {
      throw StateError(
          'Order response did not include its trusted total and payment state.');
    }
    return OrderCreationResult(
      orderId: orderId,
      totalAmount: totalAmount,
      paymentState: paymentState,
    );
  }

  Future<void> transitionOrder({
    required String orderId,
    required String action,
    required String idempotencyKey,
    String? reason,
    String? failureReason,
    String? resolution,
    String? driverId,
  }) async {
    final callable = _functions.httpsCallable('transitionOrder');
    await callable.call<Map<String, dynamic>>({
      'orderId': orderId,
      'action': action,
      'idempotencyKey': idempotencyKey,
      if (reason != null) 'reason': reason,
      if (failureReason != null) 'failureReason': failureReason,
      if (resolution != null) 'resolution': resolution,
      if (driverId != null) 'driverId': driverId,
    });
  }

  int _toMinorUnits(String rawAmount) {
    final value = rawAmount.trim();
    final match = RegExp(r'^(\d{1,7})(?:\.(\d{1,2}))?$').firstMatch(value);
    if (match == null) {
      throw const FormatException(
          'Enter an amount with at most two decimal places.');
    }

    final whole = int.parse(match.group(1)!);
    final fraction = (match.group(2) ?? '').padRight(2, '0');
    final amountMinor =
        whole * 100 + int.parse(fraction.isEmpty ? '0' : fraction);
    if (amountMinor < 1 || amountMinor > 50000) {
      throw const FormatException(
          'Transfer amount is outside the permitted limit.');
    }
    return amountMinor;
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:customer/app/models/order_model.dart';

void main() {
  test('order model converts legacy status fields', () {
    final pending = OrderModel.fromJson({
      'id': 'order-1',
      'orderStatus': 'order_pending',
    });
    expect(pending.customerStatus, 'pending');
    expect(pending.orderStatus, 'order_pending');

    final preparing = OrderModel.fromJson({
      'id': 'order-2',
      'orderStatus': 'driver_assigned',
    });
    expect(preparing.customerStatus, 'preparing');
    expect(preparing.orderStatus, 'order_accepted');
  });

  test('order model parses payment state and trusted total', () {
    final order = OrderModel.fromJson({
      'id': 'order-3',
      'customerStatus': 'completed',
      'paymentState': 'paid',
      'paymentStatus': true,
      'totalAmount': '18.75',
    });

    expect(order.orderStatus, 'order_complete');
    expect(order.paymentState, 'paid');
    expect(order.paymentStatus, isTrue);
    expect(order.totalAmount, '18.75');
  });

  test('order model preserves receipt and delivery confirmation flags', () {
    final order = OrderModel.fromJson({
      'id': 'order-4',
      'customerStatus': 'on_the_way',
      'paymentStatus': 'paid',
      'customerReceiptConfirmed': true,
      'driverDeliveryReported': true,
    });

    expect(order.orderStatus, 'driver_picked');
    expect(order.paymentStatus, isTrue);
    expect(order.paymentState, 'paid');
    expect(order.customerReceiptConfirmed, isTrue);
    expect(order.driverDeliveryReported, isTrue);
  });
}

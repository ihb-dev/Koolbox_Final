import 'package:get/get.dart';
import 'package:restaurant/constant/constant.dart';

String? missingPaymentGatewayConfig(String selectedName) {
  final pm = Constant.paymentModel;
  if (pm == null) return "Payment configuration not found. Please contact admin.".tr;
  String? missing;
  if (selectedName == pm.paypal?.name) {
    if ((pm.paypal?.paypalClient ?? '').isEmpty) {
      missing = 'PayPal Client ID';
    } else if ((pm.paypal?.paypalSecret ?? '').isEmpty) {
      missing = 'PayPal Secret';
    }
  } else if (selectedName == pm.strip?.name) {
    if ((pm.strip?.clientPublishableKey ?? '').isEmpty) {
      missing = 'Stripe Publishable Key';
    } else if ((pm.strip?.stripeSecret ?? '').isEmpty) {
      missing = 'Stripe Secret Key';
    }
  } else if (selectedName == pm.razorpay?.name) {
    if ((pm.razorpay?.razorpayKey ?? '').isEmpty) {
      missing = 'Razorpay Key';
    } else if ((pm.razorpay?.razorpaySecret ?? '').isEmpty) {
      missing = 'Razorpay Secret';
    }
  } else if (selectedName == pm.flutterWave?.name) {
    if ((pm.flutterWave?.publicKey ?? '').isEmpty) {
      missing = 'FlutterWave Public Key';
    } else if ((pm.flutterWave?.secretKey ?? '').isEmpty) {
      missing = 'FlutterWave Secret Key';
    }
  } else if (selectedName == pm.payStack?.name) {
    if ((pm.payStack?.payStackSecret ?? '').isEmpty) {
      missing = 'PayStack Secret';
    }
  } else if (selectedName == pm.mercadoPago?.name) {
    if ((pm.mercadoPago?.mercadoPagoAccessToken ?? '').isEmpty) {
      missing = 'MercadoPago Access Token';
    }
  } else if (selectedName == pm.payFast?.name) {
    if ((pm.payFast?.merchantId ?? '').isEmpty) {
      missing = 'PayFast Merchant ID';
    } else if ((pm.payFast?.merchantKey ?? '').isEmpty) {
      missing = 'PayFast Merchant Key';
    }
  } else if (selectedName == pm.midtrans?.name) {
    if ((pm.midtrans?.midtransClientKey ?? '').isEmpty) {
      missing = 'Midtrans Client Key';
    } else if ((pm.midtrans?.midtransSecretKey ?? '').isEmpty) {
      missing = 'Midtrans Secret Key';
    }
  } else if (selectedName == pm.xendit?.name) {
    if ((pm.xendit?.xenditSecretKey ?? '').isEmpty) {
      missing = 'Xendit Secret Key';
    }
  }
  if (missing == null) return null;
  return "$missing ${"is not configured. Please contact admin.".tr}";
}

import 'dart:convert';
import 'dart:developer';
import 'dart:developer' as developer;
import 'dart:io';
import 'dart:math' as maths;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:razorpay_flutter/razorpay_flutter.dart' as razor_pay_flutter;
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:restaurant/app/models/owner_model.dart';
import 'package:restaurant/app/models/payment_model/stripe_failed_model.dart';
import 'package:restaurant/app/models/product_model.dart';
import 'package:restaurant/app/models/subscription_history_model.dart';
import 'package:restaurant/app/models/subscription_plan_model.dart';
import 'package:restaurant/app/payments/flutter_wave/flutter_wave.dart';
import 'package:restaurant/app/payments/marcado_pago/mercado_pago_screen.dart';
import 'package:restaurant/app/payments/midtrans/midtrans_payment_screen.dart';
import 'package:restaurant/app/payments/pay_fast/pay_fast_screen.dart';
import 'package:restaurant/app/payments/pay_stack/pay_stack_screen.dart';
import 'package:restaurant/app/payments/pay_stack/pay_stack_url_model.dart';
import 'package:restaurant/app/payments/pay_stack/paystack_url_generator.dart';
import 'package:restaurant/app/payments/paypal/paypal_payment.dart';
import 'package:restaurant/app/payments/xendit/xendit_model.dart';
import 'package:restaurant/app/payments/xendit/xendit_payment_screen.dart';
import 'package:restaurant/app/routes/app_pages.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant/show_toast_dialogue.dart';
import 'package:restaurant/dependency/mp_integration/src/sdk.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/utils/fire_store_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:uuid/uuid.dart';

import '../../../../extension/string_extensions.dart';

class SubscriptionPlansController extends GetxController {
  RxBool isLoading = true.obs;
  RxList<SubscriptionPlanModel> subscriptionPlanList = <SubscriptionPlanModel>[].obs;
  Rx<SubscriptionPlanModel> selectedSubscription = SubscriptionPlanModel().obs;

  Rx<OwnerModel> ownerModel = OwnerModel().obs;
  RxString selectedPaymentMethod = "".obs;

  final razor_pay_flutter.Razorpay _razorpay = razor_pay_flutter.Razorpay();

  @override
  void onInit() {
    getSubscriptionPlans();
    getPaymentData();
    super.onInit();
  }

  Future<void> getSubscriptionPlans() async {
    final value = await FireStoreUtils.getSubscription();
    subscriptionPlanList.value = value;
    isLoading.value = false;
  }

  Future<void> getPaymentData() async {
    try {
      if (Constant.paymentModel!.strip!.isActive == true) {
        Stripe.publishableKey = Constant.paymentModel!.strip!.clientPublishableKey.toString();
        Stripe.merchantIdentifier = 'Koolbox';
        Stripe.instance.applySettings();
      }
      if (Constant.paymentModel!.flutterWave?.isActive == true) {
        setRef();
      }
      final owner = await FireStoreUtils.getOwnerProfile(FireStoreUtils.getCurrentUid().toString());
      if (owner != null) {
        ownerModel.value = owner;
      }
    } catch (e) {
      log('Error fetching payment data: $e');
    }
  }

  Future<void> completeSubscription() async {
    ShowToastDialog.showLoader("Please Wait..".tr);
    await FireStoreUtils.expireAllOldSubscriptions(ownerModel.value.id.toString());

    ownerModel.value.subscriptionPlanId = selectedSubscription.value.id;
    ownerModel.value.subscriptionPlan = selectedSubscription.value;
    ownerModel.value.subscriptionExpiryDate =
        selectedSubscription.value.expireDays == "-1" ? null : Constant.addDayInTimestamp(days: selectedSubscription.value.expireDays, date: Timestamp.now());
    ownerModel.value.remainingOrders = selectedSubscription.value.totalOrders;
    ownerModel.value.remainingProducts = selectedSubscription.value.totalProducts;
    await FireStoreUtils.updateOwner(ownerModel.value);

    List<ProductModel>? products = await FireStoreUtils.getProductListForSubscription(ownerModel.value.vendorId);
    int productLimit = selectedSubscription.value.totalProducts!.toInt();
    if (products != null && products.isNotEmpty) {
      for (int i = 0; i < products.length; i++) {
        if (selectedSubscription.value.totalProducts! == "-1") {
          products[i].inStock = true;
        } else if (i < productLimit) {
          products[i].inStock = true;
        } else {
          products[i].inStock = false;
        }
        await FireStoreUtils.updateProduct(products[i]);
      }
    }

    SubscriptionHistoryModel subscriptionHistory = SubscriptionHistoryModel();
    subscriptionHistory.id = Constant.getUuid();
    subscriptionHistory.ownerId = ownerModel.value.id;
    subscriptionHistory.vendorId = (ownerModel.value.vendorId != null && ownerModel.value.vendorId!.isNotEmpty) ? ownerModel.value.vendorId : "";
    subscriptionHistory.subscriptionPlan = selectedSubscription.value;
    subscriptionHistory.paymentType = selectedPaymentMethod.value;
    subscriptionHistory.expireDate =
        selectedSubscription.value.expireDays == "-1" ? null : Constant.addDayInTimestamp(days: selectedSubscription.value.expireDays, date: Timestamp.now());
    subscriptionHistory.createdAt = Timestamp.now();
    bool? value = await FireStoreUtils.setSubscriptionHistory(subscriptionHistory);
    if (value == true) {
      ShowToastDialog.toast("Subscription Plan Purchase Successfully".tr);
      Get.offAllNamed(Routes.DASHBOARD_SCREEN);
      ShowToastDialog.closeLoader();
    }
  }

  // ::::::::::::::::::::::::::::::::::::::::::::RazorPay::::::::::::::::::::::::::::::::::::::::::::::::::::
  Future<void> razorpayMakePayment({required String amount}) async {
    try {
      var options = {
        'key': Constant.paymentModel!.razorpay!.razorpayKey,
        "razorPaySecret": Constant.paymentModel!.razorpay!.razorpaySecret,
        'amount': double.parse(amount) * 100,
        "currency": "INR",
        'name': ownerModel.value.fullNameString(),
        "isSandBoxEnabled": Constant.paymentModel!.razorpay!.isSandbox,
        'external': {
          'wallets': ['paytm']
        },
        'send_sms_hash': true,
        'prefill': {'contact': ownerModel.value.phoneNumber, 'email': ownerModel.value.email},
      };

      _razorpay.open(options);
      _razorpay.on(razor_pay_flutter.Razorpay.EVENT_PAYMENT_SUCCESS, (response) {
        _handlePaymentSuccess(response);
      });
      _razorpay.on(razor_pay_flutter.Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
      _razorpay.on(razor_pay_flutter.Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    } catch (e, stack) {
      developer.log("Error during Razorpay payment: $e", stackTrace: stack);
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    // Payment success logic
    ShowToastDialog.toast("Payment successful!".tr);
    log('Payment Success: ${response.paymentId}');
    completeSubscription();
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    try {
      ShowToastDialog.toast("Payment failed. Please try again.".tr);
    } finally {
      ShowToastDialog.closeLoader();
    }
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    try {} finally {
      ShowToastDialog.closeLoader();
    }
  }

  // ::::::::::::::::::::::::::::::::::::::::::::STRIPE::::::::::::::::::::::::::::::::::::::::::::::::::::
  Future<void> stripeMakePayment({required String amount}) async {
    ShowToastDialog.showLoader("Please Wait..".tr);
    log(double.parse(amount).toStringAsFixed(0));
    try {
      Map<String, dynamic>? paymentIntentData = await createStripeIntent(amount: amount);
      if (paymentIntentData!.containsKey("error")) {
        Get.back();
        ShowToastDialog.closeLoader();
        ShowToastDialog.toast("Something went wrong, please contact admin.".tr);
      } else {
        await Stripe.instance.initPaymentSheet(
            paymentSheetParameters: SetupPaymentSheetParameters(
                paymentIntentClientSecret: paymentIntentData['client_secret'],
                allowsDelayedPaymentMethods: false,
                googlePay: const PaymentSheetGooglePay(
                  merchantCountryCode: 'US',
                  testEnv: true,
                  currencyCode: "USD",
                ),
                customFlow: true,
                style: ThemeMode.system,
                appearance: PaymentSheetAppearance(
                  colors: PaymentSheetAppearanceColors(
                    primary: AppThemeData.primary300,
                  ),
                ),
                merchantDisplayName: 'Koolbox'));
        displayStripePaymentSheet(amount: amount);
      }
    } catch (e, s) {
      log("$e \n$s");
      ShowToastDialog.toast("exception:$e \n$s");
    }
  }

  Future<void> displayStripePaymentSheet({required String amount}) async {
    try {
      await Stripe.instance.presentPaymentSheet();
      ShowToastDialog.toast("Payment successful!".tr);
      completeSubscription();
      ShowToastDialog.closeLoader();
    } on StripeException catch (e) {
      var lo1 = jsonEncode(e);
      var lo2 = jsonDecode(lo1);
      StripePayFailedModel lom = StripePayFailedModel.fromJson(lo2);
      ShowToastDialog.closeLoader();
      ShowToastDialog.toast(lom.error.message);
    } catch (e) {
      ShowToastDialog.toast(e.toString());
    }
  }

  Future createStripeIntent({required String amount}) async {
    try {
      Map<String, dynamic> body = {
        'amount': ((double.parse(amount) * 100).round()).toString(),
        'currency': "USD",
        'payment_method_types[]': 'card',
        "description": "Strip Payment",
        "shipping[name]": ownerModel.value.fullNameString(),
        "shipping[address][line1]": "510 Townsend St",
        "shipping[address][postal_code]": "98140",
        "shipping[address][city]": "San Francisco",
        "shipping[address][state]": "CA",
        "shipping[address][country]": "US",
      };
      log(Constant.paymentModel!.strip!.stripeSecret.toString());
      var stripeSecret = Constant.paymentModel!.strip!.stripeSecret;
      var response = await http.post(Uri.parse('https://api.stripe.com/v1/payment_intents'),
          body: body, headers: {'Authorization': 'Bearer $stripeSecret', 'Content-Type': 'application/x-www-form-urlencoded'});

      return jsonDecode(response.body);
    } catch (e) {
      log(e.toString());
    }
  }

  // ::::::::::::::::::::::::::::::::::::::::::::FlutterWave::::::::::::::::::::::::::::::::::::::::::::::::::::
  Future<void> flutterWaveInitiatePayment({required BuildContext context, required String amount}) async {
    try {
      final url = Uri.parse('https://api.flutterwave.com/v3/payments');
      final headers = {
        'Authorization': 'Bearer ${Constant.paymentModel!.flutterWave!.secretKey}',
        'Content-Type': 'application/json',
      };

      final body = jsonEncode({
        "tx_ref": _ref,
        "amount": amount,
        "currency": "USD",
        "redirect_url": '${Constant.paymentCallbackURL}/success',
        "payment_options": "ussd, card, barter, payattitude",
        "customer": {
          "email": Constant.ownerModel!.email.toString(),
          "phonenumber": Constant.ownerModel!.phoneNumber,
          "name": Constant.ownerModel!.firstName,
        },
        "customizations": {
          "title": "Payment for Services",
          "description": "Payment for XYZ services",
        }
      });

      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        ShowToastDialog.closeLoader();
        final value = await Get.to(FlutterWaveScreen(initialURl: data['data']['link'], callBackUrl: "${Constant.paymentModel!.flutterWave!.callBackUrl}"));
        if (value != null && value is Map<String, dynamic>) {
          if (value["status"] == true) {
            ShowToastDialog.toast("Payment successful!".tr);
            completeSubscription();
          } else {
            ShowToastDialog.toast("Transaction unsuccessful!".tr);
          }
        } else {
          ShowToastDialog.toast("Transaction unsuccessful!".tr);
        }
      } else {
        ShowToastDialog.closeLoader();
        ShowToastDialog.toast("Failed to initiate payment. Please try again.".tr);
      }
    } catch (e, stack) {
      developer.log("Error during FlutterWave payment: $e", stackTrace: stack);
      ShowToastDialog.closeLoader();
    }
  }

  String? _ref;

  void setRef() {
    try {
      maths.Random numRef = maths.Random();
      int year = DateTime.now().year;
      int refNumber = numRef.nextInt(20000);

      if (Platform.isAndroid) {
        _ref = "AndroidRef$year$refNumber";
      } else if (Platform.isIOS) {
        _ref = "IOSRef$year$refNumber";
      } else {
        _ref = "WEBRef$year$refNumber";
      }
    } catch (e, stack) {
      developer.log("Error setting reference: $e", stackTrace: stack);
      _ref = "FallbackRef${DateTime.now().millisecondsSinceEpoch}";
    }
  }

  // ::::::::::::::::::::::::::::::::::::::::::::Mercado Pago::::::::::::::::::::::::::::::::::::::::::::::::::::
  Future<void> mercadoPagoMakePayment({required BuildContext context, required String amount}) async {
    try {
      final result = await makePreference(amount);

      if (result.isNotEmpty && (result['status'] == 200 || result['status'] == 201)) {
        final paymentResult = await Get.to(
          MercadoPagoScreen(initialURl: result['response']['init_point'], callBackUrl: "${Constant.paymentModel!.mercadoPago!.callBackUrl}"),
        );

        if (paymentResult == true) {
          ShowToastDialog.toast("Payment successful!".tr);
          completeSubscription();
        } else {
          ShowToastDialog.toast("Payment failed.".tr);
        }
      } else {
        ShowToastDialog.toast("Error processing your transaction.".tr);
      }
    } catch (e, stack) {
      developer.log("Error during Mercado Pago payment: $e", stackTrace: stack);
    }
  }

  Future<Map<String, dynamic>> makePreference(String amount) async {
    try {
      final mp = MP.fromAccessToken(Constant.paymentModel!.mercadoPago!.mercadoPagoAccessToken);

      var pref = {
        "items": [
          {"title": "Wallet TopUp", "quantity": 1, "currency_id": "NGN", "unit_price": double.parse(amount)}
        ],
        "payer": {"email": Constant.ownerModel?.email ?? "customer@example.com"},
        "auto_return": "all",
        "back_urls": {"failure": "${Constant.paymentCallbackURL}/failure", "pending": "${Constant.paymentCallbackURL}/pending", "success": "${Constant.paymentCallbackURL}/success"}
      };

      var result = await mp.createPreference(pref);

      return {
        'status': 200,
        'response': result,
      };
    } catch (e, stack) {
      developer.log("Error creating Mercado Pago preference: $e", stackTrace: stack);
      return {
        'status': 500,
        'error': e.toString(),
      };
    }
  }

  // ::::::::::::::::::::::::::::::::::::::::::::Pay Fast::::::::::::::::::::::::::::::::::::::::::::::::::::
  void payFastPayment({required BuildContext context, required String amount}) async {
    try {
      final htmlData = await PayStackURLGen.getPayHTML(
        payFastSettingData: Constant.paymentModel!.payFast!,
        amount: amount.toString(),
        userModel: ownerModel.value,
      );

      if (htmlData.isEmpty) {
        ShowToastDialog.toast("Unable to generate payment request. Please try again.".tr);
        return;
      }

      final bool isDone = await Get.to(
        PayFastScreen(htmlData: htmlData, payFastSettingData: Constant.paymentModel!.payFast!),
      );

      Get.back();

      if (isDone) {
        ShowToastDialog.toast("Payment completed successfully.".tr);
        completeSubscription();
      } else {
        ShowToastDialog.toast("Payment failed.".tr);
      }
    } catch (e, stack) {
      developer.log("Error during PayFast payment: $e", stackTrace: stack);
      Get.back();
    }
  }

  // ::::::::::::::::::::::::::::::::::::::::::::PayPal::::::::::::::::::::::::::::::::::::::::::::::::::::
  Future<void> payPalPayment({required String amount}) async {
    try {
      ShowToastDialog.closeLoader();
      await Get.to(() => PaypalPayment(
            onFinish: (result) {
              try {
                if (result != null) {
                  Get.back();
                  ShowToastDialog.toast("Payment successful!".tr);
                  completeSubscription();
                } else {
                  ShowToastDialog.toast("Payment was cancelled or failed.".tr);
                }
              } catch (e) {
                ShowToastDialog.toast("Something went wrong during payment handling.".tr);
              }
            },
            price: amount,
            currencyCode: "USD",
            title: "Add Money",
            description: "Add Balance in Wallet",
          ));
    } catch (e, stack) {
      developer.log("Error during PayPal payment: $e", stackTrace: stack);
    }
  }

  // ::::::::::::::::::::::::::::::::::::::::::::PayStack::::::::::::::::::::::::::::::::::::::::::::::::::::
  Future<void> payStackPayment(String totalAmount) async {
    final value = await PayStackURLGen.payStackURLGen(
        amount: (double.parse(totalAmount) * 100).toString(), currency: "ZAR", secretKey: Constant.paymentModel!.payStack!.payStackSecret.toString(), userModel: ownerModel.value);
    if (value != null) {
      PayStackUrlModel payStackModel = value;
      ShowToastDialog.closeLoader();
      final result = await Get.to(PayStackScreen(
        secretKey: Constant.paymentModel!.payStack!.payStackSecret.toString(),
        callBackUrl: Constant.paymentModel!.payStack!.callBackUrl.toString(),
        initialURl: payStackModel.data.authorizationUrl,
        amount: totalAmount,
        reference: payStackModel.data.reference,
      ));
      if (result == true) {
        ShowToastDialog.toast("Payment successful!".tr);
        completeSubscription();
      } else {
        ShowToastDialog.toast("Payment was unsuccessful.".tr);
      }
    } else {
      ShowToastDialog.toast("An error occurred. Please contact support.".tr);
    }
  }

  // :::::::::::::::::::::::::::::::::::::::::::: Xendit ::::::::::::::::::::::::::::::::::::::::::::::::::::
  Future<void> xenditPayment({required String amount}) async {
    final value = await createXenditInvoice(amount: double.parse(amount));
    if (value != null) {
      final result = await Get.to(() => XenditPaymentScreen(apiKey: Constant.paymentModel!.xendit!.xenditSecretKey.toString(), transId: value.id, invoiceUrl: value.invoiceUrl));
      if (result == true) {
        ShowToastDialog.toast("Payment completed successfully.".tr);
        completeSubscription();
      } else {
        log("====>Payment Faild");
      }
    }
  }

  Future<XenditModel?> createXenditInvoice({required num amount}) async {
    const url = 'https://api.xendit.co/v2/invoices';

    var headers = {
      'Content-Type': 'application/json',
      'Authorization': generateBasicAuthHeader(Constant.paymentModel!.xendit!.xenditSecretKey.toString()),
    };

    final body = jsonEncode({
      'external_id': const Uuid().v1(),
      'amount': amount,
      'payer_email': Constant.ownerModel!.email.toString(),
      'description': 'Wallet Topup',
      'currency': 'IDR',
    });

    try {
      final response = await http.post(Uri.parse(url), headers: headers, body: body);

      log(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return XenditModel.fromJson(jsonDecode(response.body));
      } else {
        log("❌ Xendit Error: ${response.body}");
        return null;
      }
    } catch (e) {
      log("⚠️ Exception: $e");
      return null;
    }
  }

  String generateBasicAuthHeader(String apiKey) {
    String credentials = '$apiKey:';
    String base64Encoded = base64Encode(utf8.encode(credentials));
    return 'Basic $base64Encoded';
  }

  // :::::::::::::::::::::::::::::::::::::::::::: MidTrans ::::::::::::::::::::::::::::::::::::::::::::::::::::
  Future<void> midtransPayment({required String amount}) async {
    final url = await createMidtransPaymentLink(
      orderId: 'order-${DateTime.now().millisecondsSinceEpoch}',
      amount: double.parse(amount),
      customerEmail: Constant.ownerModel!.email.toString(),
    );

    if (url != null) {
      final result = await Get.to(() => MidtransPaymentScreen(paymentUrl: url));
      if (result == true) {
        ShowToastDialog.toast("Payment completed successfully.".tr);
        completeSubscription();
      } else {
        if (kDebugMode) {
          print("Payment Failed or Cancelled");
        }
      }
    }
  }

  Future<String?> createMidtransPaymentLink({required String orderId, required double amount, required String customerEmail}) async {
    final String ordersId = orderId.isNotEmpty ? orderId : const Uuid().v1();

    final Uri url = Uri.parse('https://api.sandbox.midtrans.com/v1/payment-links'); // Use production URL for live

    final Map<String, String> headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': generateBasicAuthHeader(Constant.paymentModel!.midtrans!.midtransSecretKey.toString()),
    };

    final Map<String, dynamic> body = {
      'transaction_details': {'order_id': ordersId, 'gross_amount': amount.toInt()},
      'item_details': [
        {'id': 'item-1', 'name': 'Sample Product', 'price': amount.toInt(), 'quantity': 1},
      ],
      'customer_details': {'first_name': 'John', 'last_name': 'Doe', 'email': customerEmail, 'phone': '081234567890'},
      'redirect_url': 'https://www.google.com?merchant_order_id=$ordersId',
      'usage_limit': 2,
    };

    final response = await http.post(url, headers: headers, body: jsonEncode(body));

    if (response.statusCode == 201 || response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      return responseData['payment_url'];
    } else {
      if (kDebugMode) {
        print('Error creating payment link: ${response.body}');
      }
      return null;
    }
  }

  @override
  void onClose() {
    _razorpay.clear();
    super.onClose();
  }
}

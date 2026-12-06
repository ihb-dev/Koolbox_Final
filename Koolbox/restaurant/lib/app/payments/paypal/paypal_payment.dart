// ignore_for_file: deprecated_member_use

import 'dart:core';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'paypal_services.dart';

class PaypalPayment extends StatefulWidget {
  final String price;
  final String currencyCode;
  final String title;
  final String description;
  final Function onFinish;

  const PaypalPayment({
    super.key,
    required this.onFinish,
    required this.price,
    required this.currencyCode,
    required this.title,
    required this.description,
  });

  @override
  State<PaypalPayment> createState() => PaypalPaymentState();
}

class PaypalPaymentState extends State<PaypalPayment> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String checkoutUrl = '';
  String executeUrl = '';
  String accessToken = '';
  String orderId = '';
  PaypalServices services = PaypalServices();
  bool isLoading = false;

  WebViewController? controller;

  @override
  void initState() {
    getCheckoutURL();
    initController();
    super.initState();
  }

  Future<void> getCheckoutURL() async {
    try {
      accessToken = await services.getAccessToken();
      Map<String, dynamic> transactions = getOrderParams();
      final res = await services.createPaypalPayment(transactions, accessToken);
      if (res != null) {
        setState(() {
          checkoutUrl = res["approvalUrl"] ?? '';
          executeUrl = res["executeUrl"] ?? '';
          orderId = res["id"] ?? '';
        });
        controller!.loadRequest(Uri.parse(checkoutUrl));
        controller!.clearCache();
      }
    } catch (e) {
      Get.back();
    }
  }

  void initController() {
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {},
          onPageStarted: (String url) {},
          onPageFinished: (String url) {},
          onWebResourceError: (WebResourceError error) {},
          onNavigationRequest: (NavigationRequest request) {
            Uri.parse(request.url);
            if (request.url.contains('https://example.com/return')) {
              final uri = Uri.parse(request.url);
              final payerID = uri.queryParameters['PayerID'];
              if (payerID != null) {
                setState(() {
                  isLoading = true;
                });
                services
                    .authorizePayment(
                        Uri.parse(executeUrl), payerID, accessToken)
                    .then((id) {
                  widget.onFinish({"orderId": orderId, "authorizeId": id});
                });
              } else {
                Navigator.of(context).pop();
              }
            }
            if (request.url.contains('https://example.com/cancel')) {
              Navigator.of(context).pop();
            }
            return NavigationDecision.navigate;
          },
        ),
      );
  }

  Map<String, dynamic> getOrderParams() {
    Map<String, dynamic> temp = {
      "intent": "AUTHORIZE",
      "purchase_units": [
        {
          "items": [
            {
              "name": widget.title.toString(),
              "description": widget.description.toString(),
              "quantity": "1",
              "unit_amount": {
                "currency_code": widget.currencyCode.toString(),
                "value": widget.price.toString()
              }
            }
          ],
          "amount": {
            "currency_code": widget.currencyCode.toString(),
            "value": widget.price.toString(),
            "breakdown": {
              "item_total": {
                "currency_code": widget.currencyCode.toString(),
                "value": widget.price.toString()
              }
            }
          }
        }
      ],
      "application_context": {
        "return_url": "https://example.com/return",
        "cancel_url": "https://example.com/cancel"
      }
    };
    return temp;
  }

  @override
  Widget build(BuildContext context) {
    if (checkoutUrl.isNotEmpty) {
      return WillPopScope(
        onWillPop: () {
          showAlertDialog(context);
          return Future(() => true);
        },
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            systemOverlayStyle: const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.dark, // Android → black
              statusBarBrightness: Brightness.light, // iOS → black
            ),
            leading: GestureDetector(
              child: const Icon(Icons.arrow_back_ios, color: Colors.black),
              onTap: () {
                showAlertDialog(context);
              },
            ),
            elevation: 0.0,
          ),
          body: isLoading
              ? Center(child: Constant.loader())
              : WebViewWidget(
                  controller: controller!,
                ),
        ),
      );
    } else {
      return WillPopScope(
        onWillPop: () {
          showAlertDialog(context);
          return Future(() => true);
        },
        child: Scaffold(
          key: _scaffoldKey,
          appBar: AppBar(
            systemOverlayStyle: const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.dark, // Android → black
              statusBarBrightness: Brightness.light, // iOS → black
            ),
            leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
                onPressed: () {
                  showAlertDialog(context);
                }),
            backgroundColor: Colors.white,
            elevation: 0.0,
          ),
          body: Center(child: Constant.loader()),
        ),
      );
    }
  }

  void showAlertDialog(BuildContext contextt) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: TextCustom(title: "Alert!".tr),
          content:
              TextCustom(title: "Would you like to cancel this payment?".tr),
          actions: [
            TextButton(
              child: TextCustom(title: "Continue to Paypal".tr),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: TextCustom(title: "Cancel Payment".tr),
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(contextt).pop();
              },
            ),
          ],
        );
      },
    );
  }
}

// ignore_for_file: file_names, depend_on_referenced_packages, deprecated_member_use

import 'dart:developer' as developer;

import 'package:driver/app/models/payment_method_model.dart';
import 'package:driver/app/widget/text_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PayFastScreen extends StatefulWidget {
  final String htmlData;
  final PayFast payFastSettingData;

  const PayFastScreen(
      {super.key, required this.htmlData, required this.payFastSettingData});

  @override
  State<PayFastScreen> createState() => _PayFastScreenState();
}

class _PayFastScreenState extends State<PayFastScreen> {
  WebViewController controller = WebViewController();

  @override
  void initState() {
    initController();
    super.initState();
  }

  void initController() {
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            // Update loading bar.
          },
          onWebResourceError: (WebResourceError error) {},
          onNavigationRequest: (NavigationRequest navigation) async {
            if (kDebugMode) {}
            if (navigation.url == widget.payFastSettingData.returnUrl) {
              Get.back(result: true);
            } else if (navigation.url == widget.payFastSettingData.notifyUrl) {
              Get.back(result: false);
            } else if (navigation.url == widget.payFastSettingData.cancelUrl) {
              _showMyDialog();
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadHtmlString((widget.htmlData));
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        _showMyDialog();
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          leading: GestureDetector(
            onTap: () {
              _showMyDialog();
            },
            child: const Icon(
              Icons.arrow_back,
            ),
          ),
        ),
        body: WebViewWidget(controller: controller),
      ),
    );
  }

  Future<void> _showMyDialog() async {
    try {
      return showDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (BuildContext context) {
          return AlertDialog(
            title: TextCustom(title: 'Cancel Payment'.tr),
            content: SingleChildScrollView(
              child: TextCustom(title: "cancelPayment?".tr),
            ),
            actions: <Widget>[
              TextButton(
                child: TextCustom(
                  title: 'Exit'.tr,
                  color: Colors.red,
                ),
                onPressed: () {
                  Get.back();
                  Get.back(result: false);
                },
              ),
              TextButton(
                child: TextCustom(
                  title: 'Continue Payment'.tr,
                  color: Colors.green,
                ),
                onPressed: () {
                  Get.back();
                },
              ),
            ],
          );
        },
      );
    } catch (e, stack) {
      developer.log(
        "Error in exit payment",
        error: e,
        stackTrace: stack,
      );
      if (kDebugMode) {}
      return;
    }
  }
}

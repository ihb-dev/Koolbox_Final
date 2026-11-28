import 'dart:convert';
import 'dart:js' as js;
import 'package:admin_panel/app/constant/constants.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:admin_panel/app/routes/app_pages.dart';
import 'package:nb_utils/nb_utils.dart';

class NotificationService {
  static final FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;

  static Future<void> initialize() async {
    await firebaseMessaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      log(":::::::::::: On Message Opened App ::::::::::::: ${message.data}");
      handleMessageClick(payload: message.data);
    });

    RemoteMessage? initialMessage = await firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      log(":::::::::::: Initial Message ::::::::::::: ${initialMessage.data}");
      handleMessageClick(payload: initialMessage.data);
    }

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      log(":::::::::::: Foreground Message ::::::::::::: ${message.data}");

      final data = message.data;

      final String title = data['title'] ?? 'Koolbox';
      final String body = data['body'] ?? '';

      _showWebNotification(title: title, body: body, payload: data);
    });

    final uri = Uri.base;

    if (uri.queryParameters.isNotEmpty) {
      Future.delayed(const Duration(seconds: 2), () {
        handleMessageClick(payload: uri.queryParameters);
      });
    }
  }

  static Future<String?> getToken() async {
    try {
      NotificationSettings settings = await firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        String? token = await firebaseMessaging.getToken(vapidKey: Constant.webNotificationKey);
        return token;
      } else {
        debugPrint('User declined or has not accepted permission');
        return null;
      }
    } catch (e) {
      debugPrint("Error getting FCM token: $e");
      return null;
    }
  }

  static Future<void> handleMessageClick({required dynamic payload}) async {
    try {
      final Map<String, dynamic> data = Map<String, dynamic>.from(payload);
      String type = data['type']?.toString() ?? "";

      log("Notification Payload Type: $type");

      BuildContext? context = navigatorKey.currentContext;
      if (context == null) return;

      switch (type) {
        case "support":
          Get.toNamed(Routes.SUPPORT_TICKET);
          break;

        case "document":
          String driverId = payload['driverId']?.toString() ?? "";
          String ownerId = payload['ownerId']?.toString() ?? "";
          if (driverId.isNotEmpty) {
            Get.toNamed(Routes.VERIFY_DELIVERY_BOY);
          } else if (ownerId.isNotEmpty) {
            Get.toNamed(Routes.NEW_RESTAURANT_JOIN_REQUEST);
          }
          break;

        case "withdraw":
          Get.toNamed(Routes.PAYOUT_REQUEST_SCREEN);
          break;

        default:
          log("No route, just open app");
      }
    } catch (e) {
      log("Error handling redirection: $e");
    }
  }

  static void _showWebNotification({
    required String title,
    required String body,
    required Map<String, dynamic> payload,
  }) {
    final payloadJson = jsonEncode(payload);

    js.context.callMethod('eval', [
      '''
if (Notification.permission === "granted") {

 const data = $payloadJson;

 const n = new Notification("$title", {
   body: "$body",
   icon: "/icons/icon-192.png",
   data: data
 });

 n.onclick = function () {
   const params = new URLSearchParams(data).toString();
   window.location.href = "/?" + params;
 };
}
'''
    ]);
  }
}

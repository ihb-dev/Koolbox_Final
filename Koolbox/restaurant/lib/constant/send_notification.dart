// ignore_for_file: depend_on_referenced_packages

import 'dart:convert';
import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:googleapis_auth/auth_io.dart'; // For OAuth 2.0
import 'package:http/http.dart' as http;
import 'package:restaurant/app/models/notification_model.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/utils/fire_store_utils.dart';

class SendNotification {
  static final _scopes = ['https://www.googleapis.com/auth/firebase.messaging'];

  static Future getCharacters() async {
    return http.get(Uri.parse(Constant.jsonFileURL.toString()));
  }

  static Future<String> getAccessToken() async {
    Map<String, dynamic> jsonData = {};
    await getCharacters().then((response) {
      jsonData = json.decode(response.body);
    });
    final serviceAccountCredentials = ServiceAccountCredentials.fromJson(jsonData);
    final client = await clientViaServiceAccount(serviceAccountCredentials, _scopes);
    return client.credentials.accessToken.data;
  }

  static Future<void> sendOneNotification({
    required String token,
    required String title,
    required String body,
    required Map<String, dynamic> payload,
    required bool isSaveNotification,
    bool isNewOrder = false,
  }) async {
    NotificationModel notificationModel = NotificationModel();

    notificationModel.id = Constant.getUuid();
    notificationModel.type = payload['type'] ?? 'general';
    notificationModel.title = title;
    notificationModel.description = body;
    notificationModel.orderId = payload['orderId'];
    notificationModel.customerId = payload['customerId'] ?? '';
    notificationModel.ownerId = payload['ownerId'] ?? '';
    notificationModel.driverId = payload['driverId'] ?? '';
    notificationModel.employeeId = payload['employeeId'] ?? '';
    notificationModel.senderId = payload['senderId'] ?? '';
    notificationModel.userType = payload['userType'] ?? '';
    notificationModel.isRead = false;
    notificationModel.createdAt = Timestamp.now();

    if (isSaveNotification) {
      await FireStoreUtils.setNotification(notificationModel);
    }

    final String accessToken = await getAccessToken();

    log("_____________________________________________________________________");
    log("token--->$token");
    log("AccessToken--->$accessToken");
    log("_____________________________________________________________________");

    Map<String, dynamic> mergedPayload = {
      ...payload,
      'isNewOrder': isNewOrder ? 'true' : 'false',
    };

    // Fixed message payload
    Map<String, dynamic> message = {
      'token': token,
      'data': {
        ...mergedPayload,
        'title': title,
        'body': body,
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
      }, // always include data for background handling
      'android': {
        'notification': {
          'channel_id': isNewOrder ? 'orders_channel' : 'default_channel',
          'title': title,
          'body': body,
          'sound': isNewOrder ? 'order_sound' : 'default',
        },
      },
      'apns': {
        'headers': {'apns-priority': '10'},
        'payload': {
          'aps': {
            'alert': {'title': title, 'body': body}, // required for display
            'sound': isNewOrder ? 'order_sound.wav' : 'default', // must exist in iOS bundle
            'content-available': 1,
          },
        },
      },
    };

    try {
      final response = await http.post(
        Uri.parse('https://fcm.googleapis.com/v1/projects/${Constant.senderId}/messages:send'),
        headers: <String, String>{
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode({'message': message}),
      );

      log("✅ Notification sent: ${response.body}");
    } catch (e) {
      log("❌ Error sending notification: $e");
    }
  }
}

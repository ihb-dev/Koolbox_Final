import 'dart:convert';
import 'dart:developer' as developer;
import 'package:driver/app/models/customer_user_model.dart';
import 'package:driver/app/models/help_support_model.dart';
import 'package:driver/app/models/order_model.dart';
import 'package:driver/app/modules/chat_screen_support/views/chat_screen_support_view.dart';
import 'package:driver/app/modules/help_support/views/help_support_view.dart';
import 'package:driver/app/modules/my_documents/views/my_documents_view.dart';
import 'package:driver/app/modules/my_wallet/views/my_wallet_view.dart';
import 'package:driver/app/modules/order_details_screen/views/orders_details_screen.dart';
import 'package:driver/app/modules/review_screen/views/review_screen_view.dart';
import 'package:driver/app/modules/signup_screen/views/widgets/select_zone_widget.dart';
import 'package:driver/utils/fire_store_utils.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessageBackgroundHandle(RemoteMessage message) async {
  developer.log("BG MESSAGE DATA: ${message.data}");
  NotificationService().handleMessageClick(payload: message.data);
}

class NotificationService {
  static final NotificationService _notificationService =
      NotificationService._internal();

  factory NotificationService() => _notificationService;

  NotificationService._internal();

  FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initInfo() async {
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
    var request = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (request.authorizationStatus == AuthorizationStatus.authorized ||
        request.authorizationStatus == AuthorizationStatus.provisional) {
      AndroidInitializationSettings initializationSettingsAndroid =
          const AndroidInitializationSettings('@mipmap/ic_launcher');
      var iosInitializationSettings = const DarwinInitializationSettings();
      final InitializationSettings initializationSettings =
          InitializationSettings(
              android: initializationSettingsAndroid,
              iOS: iosInitializationSettings);
      await flutterLocalNotificationsPlugin.initialize(
        settings: initializationSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          if (response.payload != null) {
            Map<String, dynamic> data = jsonDecode(response.payload!);
            handleMessageClick(payload: data);
          }
        },
      );

      const AndroidNotificationChannel orderChannel =
          AndroidNotificationChannel(
        'orders_channel',
        'Orders',
        description: 'Channel for new order notifications',
        importance: Importance.high,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('order_sound'),
      );

      const AndroidNotificationChannel defaultChannel =
          AndroidNotificationChannel(
        'default_channel',
        'General',
        description: 'General notifications',
        importance: Importance.high,
        playSound: true,
      );

      final androidPlugin =
          flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      await androidPlugin?.createNotificationChannel(orderChannel);
      await androidPlugin?.createNotificationChannel(defaultChannel);

      // Background handler
      FirebaseMessaging.onBackgroundMessage(firebaseMessageBackgroundHandle);
      setupInteractedMessage();
    }

    await FirebaseMessaging.instance.subscribeToTopic("koolbox-driver");
  }

  Future<void> setupInteractedMessage() async {
    RemoteMessage? initialMessage =
        await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      developer.log("TERMINATED DATA: ${initialMessage.data}");
      Future.delayed(const Duration(seconds: 4), () async {
        await handleMessageClick(payload: initialMessage.data);
      });
    }

    FirebaseMessaging.onMessage.listen((message) {
      developer.log("FG DATA: ${message.data}");
      display(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      developer.log("BG CLICK DATA: ${message.data}");
      handleMessageClick(payload: message.data);
    });
    await FirebaseMessaging.instance.subscribeToTopic("koolbox-driver");
  }

  Future<void> handleMessageClick({required dynamic payload}) async {
    try {
      final Map<String, dynamic> data = Map<String, dynamic>.from(payload);
      String type = data['type']?.toString() ?? "";

      developer.log("Redirection Triggered. Type: $type");

      switch (type) {
        case "order":
          OrderModel? bookingModel =
              await FireStoreUtils.getOrderByOrderId(data['orderId']);
          CustomerUserModel? customerUserModel =
              await FireStoreUtils.getCustomerUserData(data['customerId']);
          if (bookingModel != null) {
            Get.to(
              const OrdersDetailsScreen(),
              arguments: {
                "OrderModel": bookingModel,
                "CustomerUserModel": customerUserModel,
                "isRejected": false
              },
            );
          }
          break;

        case "wallet":
        case "wallet-topup":
          Get.to(const MyWalletView());
          break;

        case "withdraw":
          Get.to(const MyWalletView());
          break;

        case "zone":
          Get.to(SelectZoneWidget(editMode: true));
          break;

        case "document":
          Get.to(const MyDocumentsView());
          break;

        case "review":
          Get.to(const ReviewScreenView());
          break;

        case "support":
          String orderId = data['orderId'] ?? "";
          developer.log("Redirecting to HelpSupportView, orderId: $orderId");
          Get.to(
            () => HelpSupportView(),
            arguments: {"orderId": orderId},
          );
          break;

        case "support_message":
          String? orderId = data['orderId'];
          developer
              .log("Redirecting to ChatScreenSupportView, orderId: $orderId");
          if (orderId != null && orderId.isNotEmpty) {
            HelpSupportModel? model =
                await FireStoreUtils.getHelpSupportById(orderId);
            if (model != null) {
              Get.to(
                () => ChatScreenSupportView(),
                arguments: {"HelpSupportModel": model},
              );
            }
          }
          break;

        default:
          developer.log("Unknown notification type: $type");
          break;
      }
    } catch (e) {
      developer.log("Error handling redirection: $e");
    }
  }

  static Future<String> getToken() async {
    String? token;
    try {
      token = await FirebaseMessaging.instance.getToken();
    } catch (e) {
      developer.log("Error Getting Token :", error: e);
    }
    return token ?? '';
  }

  void display(RemoteMessage message) async {
    try {
      bool isBooking = message.data['isNewOrder'] == 'true';
      AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        isBooking ? 'orders_channel' : 'default_channel',
        isBooking ? 'Orders' : 'General',
        channelDescription: 'Order Notifications',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        sound: isBooking
            ? const RawResourceAndroidNotificationSound('order_sound')
            : null,
      );

      DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentSound: true,
        sound: isBooking ? 'order_sound.wav' : null,
      );

      NotificationDetails details =
          NotificationDetails(android: androidDetails, iOS: iosDetails);

      await flutterLocalNotificationsPlugin.show(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title: message.notification?.title,
        body: message.notification?.body,
        notificationDetails: details,
        payload: jsonEncode(message.data),
      );
    } on Exception {
      if (kDebugMode) {}
    }
  }
}

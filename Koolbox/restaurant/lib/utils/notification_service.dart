import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:restaurant/app/models/help_support_model.dart';
import 'package:restaurant/app/models/order_model.dart';
import 'package:restaurant/app/modules/add_restaurant_screen/views/widget/upload_document.dart';
import 'package:restaurant/app/modules/chat_screen_support/views/chat_screen_support_view.dart';
import 'package:restaurant/app/modules/help_support/views/help_support_view.dart';
import 'package:restaurant/app/modules/my_wallet/views/my_wallet_view.dart';
import 'package:restaurant/app/modules/order_detail_screen/views/order_detail_screen_view.dart';
import 'package:restaurant/app/modules/review_screen/views/review_screen_view.dart';
import 'package:restaurant/firebase_options.dart';

import 'fire_store_utils.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessageBackgroundHandle(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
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
    try {
      developer
          .log("initInfo ▶ A: setForegroundNotificationPresentationOptions");
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      developer.log("initInfo ▶ B: requestPermission");
      var request = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );
      developer.log("initInfo ▶ C: permission=${request.authorizationStatus}");

      if (request.authorizationStatus == AuthorizationStatus.authorized ||
          request.authorizationStatus == AuthorizationStatus.provisional) {
        const AndroidInitializationSettings initializationSettingsAndroid =
            AndroidInitializationSettings('@mipmap/ic_launcher');
        var iosInitializationSettings = const DarwinInitializationSettings();
        final InitializationSettings initializationSettings =
            InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: iosInitializationSettings,
        );

        developer.log("initInfo ▶ D: flutterLocalNotifications.initialize");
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

        final androidPlugin = flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();

        developer.log("initInfo ▶ E: createNotificationChannel(orders)");
        await androidPlugin?.createNotificationChannel(orderChannel);
        developer.log("initInfo ▶ F: createNotificationChannel(default)");
        await androidPlugin?.createNotificationChannel(defaultChannel);

        // Background handler
        developer.log("initInfo ▶ G: onBackgroundMessage");
        FirebaseMessaging.onBackgroundMessage(firebaseMessageBackgroundHandle);

        developer.log("initInfo ▶ H: setupInteractedMessage");
        setupInteractedMessage();
      }
    } catch (e, stack) {
      if (kDebugMode) {
        developer.log('Error initializing notification service: $e',
            error: e, stackTrace: stack);
      }
    }
    // Fire-and-forget so a slow/stuck subscribeToTopic (common on iOS
    // without an APNs token) never blocks app startup.
    developer.log("initInfo ▶ I: subscribeToTopic (fire-and-forget)");
    unawaited(
      FirebaseMessaging.instance.subscribeToTopic("koolbox-restaurant").then(
            (_) => developer.log("initInfo ✅ subscribeToTopic OK"),
            onError: (e) =>
                developer.log("initInfo ⚠ subscribeToTopic failed: $e"),
          ),
    );
    developer.log("initInfo ▶ DONE");
  }

  Future<void> setupInteractedMessage() async {
    // TERMINATED
    RemoteMessage? initialMessage =
        await FirebaseMessaging.instance.getInitialMessage();

    if (initialMessage != null) {
      developer.log("TERMINATED DATA: ${initialMessage.data}");
      Future.delayed(const Duration(seconds: 4), () async {
        await handleMessageClick(payload: initialMessage.data);
      });
    }

    // BACKGROUND CLICK
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      developer.log("BG CLICK DATA: ${message.data}");
      handleMessageClick(payload: message.data);
    });

    // FOREGROUND
    FirebaseMessaging.onMessage.listen((message) {
      developer.log("FG DATA: ${message.data}");
      display(message);
    });

    await FirebaseMessaging.instance.subscribeToTopic("koolbox-restaurant");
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
          if (bookingModel != null) {
            Get.to(() => OrderDetailScreenView(),
                arguments: {"BookingModel": bookingModel},
                preventDuplicates: true);
          }
          break;

        case "wallet":
        case "wallet-topup":
          Get.to(const MyWalletView());
          break;

        case "withdraw":
          Get.to(const MyWalletView());
          break;

        case "document":
          Get.to(const UploadDocumentView());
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
    String? token = await FirebaseMessaging.instance.getToken();
    return token!;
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

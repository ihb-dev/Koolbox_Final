import 'dart:developer';

import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/notification_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class NotificationsController extends GetxController {
  RxString title = "Notifications".obs;
  RxBool isLoading = true.obs;
  RxList<NotificationModel> notificationList = <NotificationModel>[].obs;
  var groupedNotifications = <String, List<NotificationModel>>{}.obs;

  @override
  void onInit() {
    getNotifications();
    super.onInit();
  }

  void getNotifications() {
    try {
      FireStoreUtils.getNotificationList().then((snapshot) {
        try {
          notificationList.value = snapshot;
          groupNotificationsByDate();
          isLoading.value = false;
        } catch (e, stack) {
          log("Error processing notifications: $e", stackTrace: stack);
          isLoading.value = false;
        }
      }, onError: (error, stack) {
        log("Error fetching notifications: $error", stackTrace: stack);
        isLoading.value = false;
      });
    } catch (e, stack) {
      log("Error fetching notifications: $e", stackTrace: stack);
      isLoading.value = false;
    }
  }

  Future<void> markAsaRead() async {
    ShowToastDialog.showLoader("Please Wait");
    for (var notification in notificationList) {
      notification.isRead = true;
      await FireStoreUtils.setNotification(notification);
    }
    getNotifications();
    ShowToastDialog.closeLoader();
  }

  void groupNotificationsByDate() {
    try {
      Map<String, List<NotificationModel>> tempGroupedNotifications = {};

      for (var notification in notificationList) {
        if (notification.createdAt != null) {
          final DateTime date = notification.createdAt!.toDate();
          final String dateLabel = getDateLabel(date);

          tempGroupedNotifications.putIfAbsent(dateLabel, () => []);
          tempGroupedNotifications[dateLabel]!.add(notification);
        }
      }

      groupedNotifications.value = tempGroupedNotifications;
    } catch (e, stack) {
      log("Error grouping notifications: $e", stackTrace: stack);
      ShowToastDialog.errorToast("Failed to group notifications.");
    }
  }

  String getDateLabel(DateTime date) {
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final notificationDate = DateTime(date.year, date.month, date.day);

    if (notificationDate == today) {
      return "Today";
    } else if (notificationDate == yesterday) {
      return "Yesterday";
    } else {
      return DateFormat('d MMM, yyyy').format(date); // 1 Feb, 2026
    }
  }
}

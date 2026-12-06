// ignore_for_file: depend_on_referenced_packages

import 'dart:developer' as developer;

import 'package:customer/app/models/notification_model.dart';
import 'package:customer/constant/collection_name.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;

import '../../../../constant/show_toast_dialog.dart';

class NotificationScreenController extends GetxController {
  RxBool isLoading = false.obs;
  RxBool isMoreLoading = false.obs;
  RxBool hasMore = true.obs;

  ScrollController scrollController = ScrollController();
  RxList<NotificationModel> notificationList = <NotificationModel>[].obs;
  RxList<NotificationModel> olderNotifications = <NotificationModel>[].obs;
  static FirebaseFirestore fireStore = FirebaseFirestore.instance;

  var groupedNotifications = <String, List<NotificationModel>>{}.obs;

  DocumentSnapshot? lastDocument;

  final int limit = 20;

  @override
  void onInit() {
    scrollController.addListener(() {
      if (scrollController.position.pixels ==
          scrollController.position.maxScrollExtent) {
        getNotifications(isLoadMore: true);
      }
    });
    getNotifications();
    super.onInit();
  }

  Future<void> getNotifications({bool isLoadMore = false}) async {
    if (isMoreLoading.value || !hasMore.value) return;

    if (FireStoreUtils.getCurrentUid() == null) {
      groupedNotifications.clear();
      isLoading.value = false;
      return;
    }
    if (!isLoadMore) {
      isLoading.value = true;
      notificationList.clear();
      lastDocument = null;
      hasMore.value = true;
    } else {
      isMoreLoading.value = true;
    }

    try {
      Query query = FireStoreUtils.fireStore
          .collection(CollectionName.notification)
          .where('customerId', isEqualTo: FireStoreUtils.getCurrentUid())
          .where("userType", isEqualTo: Constant.user)
          .orderBy('createdAt', descending: true)
          .limit(limit);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument!);
      }

      QuerySnapshot snapshot = await query.get();

      if (snapshot.docs.isNotEmpty) {
        lastDocument = snapshot.docs.last;

        List<NotificationModel> newList = snapshot.docs
            .map((doc) =>
                NotificationModel.fromJson(doc.data() as Map<String, dynamic>))
            .toList();

        notificationList.addAll(newList);
        groupNotificationsByDate();
      }

      if (snapshot.docs.length < limit) {
        hasMore.value = false;
      }
    } catch (e) {
      ShowToastDialog.showToast("Failed to load notifications");
    } finally {
      isLoading.value = false;
      isMoreLoading.value = false;
    }
  }

  void groupNotificationsByDate() {
    try {
      Map<String, List<NotificationModel>> tempGroupedNotifications = {};

      for (var notification in notificationList) {
        if (notification.createdAt != null) {
          String formattedDate =
              DateFormat('dd/MM/yyyy').format(notification.createdAt!.toDate());
          tempGroupedNotifications.putIfAbsent(formattedDate, () => []);
          tempGroupedNotifications[formattedDate]!.add(notification);
        }
      }

      groupedNotifications.value = tempGroupedNotifications;
    } catch (e, stack) {
      developer.log("Error grouping notifications: $e", stackTrace: stack);
      ShowToastDialog.showToast("Failed to group notifications: $e");
    }
  }

  Future<void> deleteNotification(NotificationModel notification) async {
    try {
      await fireStore
          .collection(CollectionName.notification)
          .doc(notification.id)
          .delete();

      notificationList.removeWhere((n) => n.id == notification.id);
      groupNotificationsByDate();

      ShowToastDialog.showToast("Notification deleted successfully.".tr);
    } catch (e, stack) {
      developer.log("Error deleting notification: $e", stackTrace: stack);
      ShowToastDialog.showToast("Failed to delete notification: $e");
    }
  }

  Future<void> deleteAllNotification() async {
    try {
      if (FireStoreUtils.getCurrentUid() == null) return;
      isLoading.value == true;

      QuerySnapshot snapshot = await fireStore
          .collection(CollectionName.notification)
          .where("customerId", isEqualTo: FireStoreUtils.getCurrentUid())
          .where("userType", isEqualTo: Constant.user)
          .get();

      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
      notificationList.clear();
      groupedNotifications.clear();
      lastDocument = null;
      hasMore.value = true;

      ShowToastDialog.showToast("All notifications deleted successfully.".tr);
    } catch (e, stack) {
      developer.log("Error deleting all notifications: $e", stackTrace: stack);
      ShowToastDialog.showToast("Failed to delete notifications: $e");
    } finally {
      isLoading.value = false;
    }
  }
}

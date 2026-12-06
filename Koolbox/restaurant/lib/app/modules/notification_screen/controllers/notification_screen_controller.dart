// ignore_for_file: depend_on_referenced_packages

import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:restaurant/app/models/notification_model.dart';
import 'package:restaurant/constant/collection_name.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant/show_toast_dialogue.dart';
import 'package:restaurant/utils/fire_store_utils.dart';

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
          .where('ownerId', isEqualTo: FireStoreUtils.getCurrentUid())
          .where("userType", isEqualTo: Constant.restaurant)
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
      ShowToastDialog.toast("Failed to load notifications");
    } finally {
      isLoading.value = false;
      isMoreLoading.value = false;
    }
  }

  void groupNotificationsByDate() {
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
  }

  Future<void> deleteNotification(NotificationModel notification) async {
    try {
      await fireStore
          .collection(CollectionName.notification)
          .doc(notification.id)
          .delete();

      groupNotificationsByDate();
    } catch (e, stack) {
      developer.log(
        'Error deleting notification: $e',
        error: e,
        stackTrace: stack,
      );
    }
  }

  Future<void> deleteAllNotification() async {
    try {
      if (FireStoreUtils.getCurrentUid() == null) return;

      isLoading.value = true;

      QuerySnapshot snapshot = await fireStore
          .collection(CollectionName.notification)
          .where("ownerId", isEqualTo: FireStoreUtils.getCurrentUid())
          .where("userType", isEqualTo: Constant.restaurant)
          .get();

      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
      notificationList.clear();
      groupedNotifications.clear();
      lastDocument = null;
      hasMore.value = true;

      ShowToastDialog.toast("All notifications deleted successfully.".tr);
    } catch (e, stack) {
      developer.log("Error deleting all notifications: $e", stackTrace: stack);
      ShowToastDialog.toast("Failed to delete notifications: $e");
    } finally {
      isLoading.value = false;
    }
  }
}

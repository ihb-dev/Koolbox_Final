import 'dart:async';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:flutter/foundation.dart';
import 'package:restaurant/app/models/help_support_model.dart';
import 'package:restaurant/app/models/order_model.dart';
import 'package:restaurant/constant/collection_name.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/utils/fire_store_utils.dart';
import 'package:get/get.dart';

class HelpSupportController extends GetxController {
  RxBool isLoading = true.obs;
  List<HelpReasonModel> helpSupportReason = Constant.helpSupportReason;
  RxSet<int> expandedIndexes = <int>{}.obs;
  Rx<OrderModel> orderModel = OrderModel().obs;
  RxString orderId = "".obs;
  RxBool isChatAlreadyOpen = false.obs;
  RxList<HelpSupportModel> activeChats = <HelpSupportModel>[].obs;
  RxList<HelpSupportModel> pastChats = <HelpSupportModel>[].obs;

  StreamSubscription? _activeChatSub;
  StreamSubscription? _pastChatSub;

  @override
  void onInit() {
    getArguments();
    super.onInit();
  }

  @override
  void onClose() {
    _activeChatSub?.cancel();
    _pastChatSub?.cancel();
    super.onClose();
  }

  @override
  void dispose() {
    _activeChatSub?.cancel();
    _pastChatSub?.cancel();
    super.dispose();
  }

  Future<void> getArguments() async {
    dynamic argumentData = Get.arguments;
    if (argumentData != null) {
      orderId.value = argumentData["orderId"] ?? "";
    }

    if (orderId.value.isNotEmpty) {
      final value = await FireStoreUtils.getOrderByOrderId(orderId.value);
      if (value != null) {
        orderModel.value = value;
      }
      if (kDebugMode) {
        print("order Id : ${orderModel.value.id}");
      }
      fetchActiveHelpSupportChats(Constant.owner);
      fetchPastHelpSupportChats(Constant.owner);
      isLoading.value = false;
    }
  }

  void toggleExpand(int index) {
    if (expandedIndexes.contains(index)) {
      expandedIndexes.remove(index);
    } else {
      expandedIndexes.add(index);
    }
  }

  void fetchActiveHelpSupportChats(String type) {
    if (orderId.value.isEmpty) return;

    _activeChatSub?.cancel();

    _activeChatSub = FirebaseFirestore.instance
        .collection(CollectionName.helpSupportChat)
        .where("orderId", isEqualTo: orderId.value)
        .where("status",
            whereIn: [Constant.ticketPending, Constant.ticketActive])
        .where("type", isEqualTo: type)
        .snapshots()
        .listen((querySnapshot) {
          final list = querySnapshot.docs
              .map((doc) => HelpSupportModel.fromJson(doc.data()))
              .toList();
          activeChats.value = list;
        });
  }

  void fetchPastHelpSupportChats(String type) {
    if (orderId.value.isEmpty) return;

    _pastChatSub?.cancel();

    _pastChatSub = FirebaseFirestore.instance
        .collection(CollectionName.helpSupportChat)
        .where("orderId", isEqualTo: orderId.value)
        .where("status", isEqualTo: Constant.ticketComplete)
        .where("type", isEqualTo: type)
        .snapshots()
        .listen((querySnapshot) {
      final list = querySnapshot.docs
          .map((doc) => HelpSupportModel.fromJson(doc.data()))
          .toList();
      pastChats.value = list;
      log("ListPastChat : ${pastChats.length}");
    });
  }
}

// ignore_for_file: depend_on_referenced_packages

import 'package:customer/app/models/employee_model.dart';
import 'package:customer/app/models/help_support_model.dart';
import 'package:customer/constant/collection_name.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;

class ChatScreenSupportController extends GetxController {
  Rx<HelpSupportModel> helpSupportChatModel = HelpSupportModel().obs;
  List<HelpReasonModel> helpSupportReason = Constant.helpSupportReason;
  Rx<EmployeeModel> receiverUserModel = EmployeeModel().obs;
  Rx<TextEditingController> messageController = TextEditingController().obs;
  RxBool isLoading = true.obs;
  RxBool canChat = false.obs;
  late String supportChatId;
  RxString issue = "".obs;

  @override
  void onInit() {
    super.onInit();
    getArguments();
  }

  Future<void> getArguments() async {
    isLoading.value = true;

    final args = Get.arguments;
    if (args != null) {
      helpSupportChatModel.value = args["HelpSupportModel"];
      supportChatId = helpSupportChatModel.value.id!;
      issue.value = helpSupportChatModel.value.issue ?? "";

      // Use static employeeId
      // helpSupportChatModel.value.employeeId ??= "u7c46wqxradNGC7KwTbLdHnEA132";
      // receiverUserModel.value = EmployeeModel(id: helpSupportChatModel.value.employeeId);
      // canChat.value = true;

      canChat.value = helpSupportChatModel.value.employeeId != null &&
          helpSupportChatModel.value.closeAt == null;
      if (canChat.value) {
        await _loadEmployee(helpSupportChatModel.value.employeeId!);
      }
      await sendStaticIssueIfNotExists();
    }

    isLoading.value = false;
  }

  Future<void> _loadEmployee(String employeeId) async {
    final emp = await FireStoreUtils.getEmployeeProfile(employeeId);
    if (emp != null) receiverUserModel.value = emp;
  }

  Future<void> sendStaticIssueIfNotExists() async {
    if (issue.value.trim().isEmpty) return;

    final chatRef = FireStoreUtils.fireStore
        .collection(CollectionName.helpSupportChat)
        .doc(supportChatId)
        .collection("chats");

    final existing =
        await chatRef.where("type", isEqualTo: "issue").limit(1).get();

    if (existing.docs.isNotEmpty) return;

    await chatRef.add({
      "message": issue.value,
      "senderId": Constant.userModel!.id,
      "receiverId": "support",
      "type": "issue",
      "timestamp": Timestamp.now(),
      "seen": true,
    });
  }

  /// 🔹 SEND MESSAGE
  Future<void> sendMessage() async {
    if (!canChat.value) return;

    final text = messageController.value.text.trim();
    if (text.isEmpty) return;

    final data = {
      "message": text,
      "senderId": Constant.userModel!.id,
      "receiverId": receiverUserModel.value.id,
      "type": "text",
      "timestamp": Timestamp.now(),
      "seen": false,
    };

    messageController.value.clear();

    await FireStoreUtils.fireStore
        .collection(CollectionName.helpSupportChat)
        .doc(supportChatId)
        .collection("chats")
        .add(data);
  }
}

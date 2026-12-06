import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:restaurant/app/models/employee_model.dart';
import 'package:restaurant/app/models/help_support_model.dart';
import 'package:restaurant/constant/collection_name.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant/send_notification.dart';
import 'package:restaurant/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
      "senderId": Constant.ownerModel!.id,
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
      "senderId": Constant.ownerModel!.id,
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

    EmployeeModel? employeeModel = await FireStoreUtils.getEmployeeProfile(
        helpSupportChatModel.value.employeeId!);
    if (employeeModel != null &&
        employeeModel.fcmToken != null &&
        employeeModel.fcmToken!.isNotEmpty) {
      await SendNotification.sendOneNotification(
        isSaveNotification: false,
        isNewOrder: false,
        token: employeeModel.fcmToken!,
        title: Constant.ownerModel!.fullNameString(),
        body: text,
        payload: {
          "orderId": helpSupportChatModel.value.id,
          "employeeId": employeeModel.id,
          "senderId": FireStoreUtils.getCurrentUid(),
          "type": "support_message",
          'userType': Constant.employee
        },
      );
    }
  }
}

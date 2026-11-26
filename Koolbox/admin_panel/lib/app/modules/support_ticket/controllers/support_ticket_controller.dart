import 'dart:developer';

import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/send_notification.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/driver_user_model.dart';
import 'package:admin_panel/app/models/employee_model.dart';
import 'package:admin_panel/app/models/help_support_model.dart';
import 'package:admin_panel/app/models/owner_model.dart';
import 'package:admin_panel/app/models/user_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import '../../../constant/collection_name.dart';

class SupportTicketController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();

  RxBool isLoading = true.obs;
  RxString titleDialog = "Support Ticket Details".obs;
  RxString title = "Support Ticket".obs;

  RxList<HelpSupportModel> supportTicketList = <HelpSupportModel>[].obs;
  RxInt currentPage = 1.obs;
  RxInt totalPage = 1.obs;
  RxString totalItemPerPage = '5'.obs;
  RxList<HelpSupportModel> currentPageTickets = <HelpSupportModel>[].obs;

  Rx<HelpSupportModel> supportTicketModel = HelpSupportModel().obs;
  Rx<EmployeeModel> employeeModel = EmployeeModel().obs;
  Rx<TextEditingController> messageController = TextEditingController().obs;

  @override
  void onInit() {
    loadData();
    super.onInit();
  }

  Future<void> loadData() async {
    totalItemPerPage.value = Constant.numOfPageIemList.first;
    await getUserProfile();
    await fetchAllTickets();
    isLoading.value = false;
  }

  Future<void> getUserProfile() async {
    try {
      await FireStoreUtils.getAdminProfile(FireStoreUtils.getCurrentUid()).then(
        (value) {
          if (value != null) {
            employeeModel.value = value;
          }
        },
      );
    } catch (e) {
      log("Error in get Employee Profile :$e");
    }
  }

  String getIssueDescription(String? issue) {
    if (issue == null || issue.isEmpty) return "-";
    try {
      final reason = Constant.helpReasonList.firstWhere((e) => e.title == issue);
      return reason.description?.trim().isNotEmpty == true ? reason.description! : "-";
    } catch (e) {
      return "-";
    }
  }

  bool hasOtherActiveTickets(String currentTicketId) {
    return supportTicketList.any(
      (t) => t.status == Constant.ticketActive && t.id != currentTicketId,
    );
  }

  Future<void> fetchAllTickets() async {
    try {
      supportTicketList.clear();

      Query query = FirebaseFirestore.instance.collection(CollectionName.helpSupportChat);

      if (employeeModel.value.roleId == Constant.supportRoleId) {
        query = query.where('employeeId', isEqualTo: employeeModel.value.id);
      }

      query.orderBy('openAt', descending: true).snapshots().listen((snapshot) {
        supportTicketList.value = snapshot.docs.map((e) => HelpSupportModel.fromJson(e.data() as Map<String, dynamic>)).toList();

        currentPage.value = 1;
        setPagination(totalItemPerPage.value);

        log("✅ Tickets updated: ${supportTicketList.length}");
      });
    } catch (e) {
      log("❌ Error fetching tickets: $e");
    }
  }

  Future<void> removeTicket(HelpSupportModel bookingModel) async {
    await FirebaseFirestore.instance.collection(CollectionName.helpSupportChat).doc(bookingModel.id).delete().then((value) {
      ShowToastDialog.successToast("Ticket deleted.".tr);
    }).catchError((error) {
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    });
  }

  Future<void> sendMessage() async {
    final ticket = supportTicketModel.value;

    if (messageController.value.text.trim().isEmpty || ticket.employeeId == null || ticket.id == null || ticket.userId == null) {
      debugPrint("❌ SendMessage failed → text/userId/ticketId/receiverId null");
      debugPrint("text: ${messageController.value.text.trim()}, userId: ${ticket.employeeId}, ticketId: ${ticket.id}, receiverId: ${ticket.userId}");
      return;
    }

    final data = {
      "message": messageController.value.text.trim(),
      "senderId": ticket.employeeId,
      "receiverId": ticket.userId,
      "type": "text",
      "timestamp": Timestamp.now(),
      "seen": false,
    };

    EmployeeModel? employee = await FireStoreUtils.getAdminProfile(ticket.employeeId.toString());
    await FireStoreUtils.fireStore.collection(CollectionName.helpSupportChat).doc(ticket.id).collection("chats").add(data);

    if (ticket.type == Constant.user) {
      UserModel? customer = await FireStoreUtils.getCustomerByCustomerID(ticket.userId.toString());
      if (customer != null && customer.fcmToken != null && customer.fcmToken!.isNotEmpty) {
        SendNotification.sendOneNotification(
          isSaveNotification: false,
          isNewOrder: false,
          token: customer.fcmToken!,
          title: employee!.fullNameString(),
          body: messageController.value.text.trim(),
          payload: {"orderId": ticket.id, "customerId": customer.id, "senderId": FireStoreUtils.getCurrentUid(), "type": "support_message",'userType': Constant.user},
        );
      }
    } else if (ticket.type == Constant.owner) {
      OwnerModel? ownerModel = await FireStoreUtils.getOwnerByOwnerId(ticket.userId.toString());
      if (ownerModel != null && ownerModel.fcmToken != null && ownerModel.fcmToken!.isNotEmpty) {
        SendNotification.sendOneNotification(
          isSaveNotification: false,
          isNewOrder: false,
          token: ownerModel.fcmToken!,
          title: employee!.fullNameString(),
          body: messageController.value.text.trim(),
          payload: {"orderId": ticket.id, "ownerId": ownerModel.id, "senderId": FireStoreUtils.getCurrentUid(), "type": "support_message",'userType': Constant.restaurant},
        );
      }
    } else if (ticket.type == Constant.driver) {
      DriverUserModel? driverUserModel = await FireStoreUtils.getDriverByDriverID(ticket.userId.toString());
      if (driverUserModel != null && driverUserModel.fcmToken != null && driverUserModel.fcmToken!.isNotEmpty) {
        SendNotification.sendOneNotification(
          isSaveNotification: false,
          isNewOrder: false,
          token: driverUserModel.fcmToken!,
          title: employee!.fullNameString(),
          body: messageController.value.text.trim(),
          payload: {"orderId": ticket.id, "driverId": driverUserModel.driverId, "senderId": FireStoreUtils.getCurrentUid(), "type": "support_message",'userType': Constant.driver},
        );
      }
    } else {
      debugPrint("❌ Unknown ticket type: ${ticket.type}");
      return;
    }
    messageController.value.clear();
    debugPrint("✅ Message sent successfully");
  }

  void setPagination(String page) {
    totalItemPerPage.value = page;
    int itemsPerPage;

    if (page == 'All') {
      itemsPerPage = supportTicketList.isEmpty ? 1 : supportTicketList.length;
    } else {
      itemsPerPage = int.parse(page);
    }
    totalPage.value = (supportTicketList.length / itemsPerPage).ceil();
    if (totalPage.value == 0) totalPage.value = 1;

    int startIndex = (currentPage.value - 1) * itemsPerPage;
    if (startIndex >= supportTicketList.length) {
      currentPage.value = 1;
      startIndex = 0;
    }

    int endIndex = startIndex + itemsPerPage;
    if (endIndex > supportTicketList.length) {
      endIndex = supportTicketList.length;
    }
    if (supportTicketList.isNotEmpty) {
      currentPageTickets.value = supportTicketList.sublist(startIndex, endIndex);
    } else {
      currentPageTickets.clear();
    }

    log("📄 Page: ${currentPage.value} / ${totalPage.value}, "
        "Showing: $startIndex - $endIndex of ${supportTicketList.length}");
  }

  int pageValue(String data) {
    if (data == 'All') {
      return supportTicketList.length;
    } else {
      return int.parse(data);
    }
  }
}

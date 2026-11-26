import 'dart:developer';

import 'package:admin_panel/app/constant/collection_name.dart';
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

class SupportUserDashboardController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();

  RxBool isLoading = true.obs;
  RxString title = "Support Dashboard".obs;
  RxString titleDialog = "Support Ticket Details".obs;
  RxList<HelpSupportModel> supportTicketList = <HelpSupportModel>[].obs;
  RxList<HelpSupportModel> allSupportTicketList = <HelpSupportModel>[].obs;
  RxInt allTickets = 0.obs;
  RxInt allPending = 0.obs;
  RxInt todayPending = 0.obs;
  RxInt todayActive = 0.obs;

  RxInt currentPage = 1.obs;
  RxInt totalPage = 1.obs;
  RxInt startIndex = 0.obs;
  RxInt endIndex = 0.obs;
  RxString totalItemPerPage = '5'.obs;
  RxList<HelpSupportModel> currentPageTickets = <HelpSupportModel>[].obs;

  Rx<HelpSupportModel> supportTicketModel = HelpSupportModel().obs;
  Rx<UserModel> userModel = UserModel().obs;
  Rx<EmployeeModel> employeeModel = EmployeeModel().obs;
  Rx<TextEditingController> messageController = TextEditingController().obs;
  RxBool isOnline = true.obs;

  @override
  void onInit() {
    totalItemPerPage.value = Constant.numOfPageIemList.first;
    isLoading.value = true;
    initData();
    isLoading.value = false;
    super.onInit();
  }

  Future<void> initData() async {
    try {
      await getUserProfile();
      await fetchAllTickets();
    } catch (e) {
      log("Error during initData: $e");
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

  Future<void> getUserProfile() async {
    try {
      await FireStoreUtils.getAdminProfile(FireStoreUtils.getCurrentUid()).then(
        (value) {
          if (value != null) {
            employeeModel.value = value;
            isOnline.value = value.isOnline!;
          }
        },
      );
    } catch (e) {
      log("Error in get Employee Profile :$e");
    }
  }

  Future<void> toggleOnlineStatus() async {
    try {
      if (isOnline.value && hasActiveTickets) {
        ShowToastDialog.errorToast("You have active tickets. Please close them before going offline.".tr);
        return;
      }
      isOnline.toggle();
      if (Constant.employeeModel != null) {
        Constant.employeeModel!.isOnline = isOnline.value;
      }
      await FirebaseFirestore.instance.collection(CollectionName.admin).doc(Constant.employeeModel!.id).update({'isOnline': isOnline.value});
      debugPrint("🟢 Agent online status: ${isOnline.value}");
    } catch (e) {
      debugPrint("❌ Failed to update online status: $e");
      ShowToastDialog.errorToast("Failed to update online status");
      isOnline.toggle();
    }
  }

  bool get hasActiveTickets {
    return allSupportTicketList.any((t) => t.status == Constant.ticketActive);
  }

  bool hasOtherActiveTickets(String currentTicketId) {
    return allSupportTicketList.any((t) => t.status == Constant.ticketActive && t.id != currentTicketId);
  }

  Future<void> fetchAllTickets() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);

    Query query = FirebaseFirestore.instance.collection(CollectionName.helpSupportChat);

    if (employeeModel.value.roleId == Constant.supportRoleId) {
      query = query.where('employeeId', isEqualTo: employeeModel.value.id);
    }

    query.snapshots().listen((event) {
      final fetchedTickets = event.docs.map((e) => HelpSupportModel.fromJson(e.data() as Map<String, dynamic>)).toList();

      /// ✅ STORE ALL TICKETS
      allSupportTicketList.value = fetchedTickets;

      /// ✅ TOTAL COUNTS (ALL)
      allTickets.value = fetchedTickets.length;
      allPending.value = fetchedTickets.where((t) => t.status == Constant.ticketPending).length;

      /// ✅ FILTER ONLY TODAY FOR DASHBOARD
      supportTicketList.value = fetchedTickets.where((t) {
        bool isToday = t.openAt != null && t.openAt!.toDate().isAfter(startOfDay);
        bool isRelevantStatus = t.status == Constant.ticketPending || t.status == Constant.ticketActive;

        return isToday && isRelevantStatus;
      }).toList();

      todayPending.value = supportTicketList.where((t) => t.status == Constant.ticketPending).length;

      todayActive.value = supportTicketList.where((t) => t.status == Constant.ticketActive).length;

      supportTicketList.sort((a, b) => (b.openAt ?? Timestamp.now()).compareTo(a.openAt ?? Timestamp.now()));

      setPagination(totalItemPerPage.value);

      log("✅ Tickets refreshed");
    });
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

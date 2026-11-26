// ignore_for_file: depend_on_referenced_packages

import 'dart:developer';

import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/send_notification.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/add_address_model.dart';
import 'package:admin_panel/app/models/order_model.dart';
import 'package:admin_panel/app/models/user_model.dart';
import 'package:admin_panel/app/models/wallet_transaction_model.dart';
import 'package:admin_panel/app/pdf_generate/generate_pdf_order.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;

import '../../../constant/order_status.dart';

class CustomerDetailScreenController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();
  RxString title = "Customer Details".tr.obs;
  RxString transactionTitle = "Wallet Transaction".tr.obs;
  RxString addressTitle = "Address History".tr.obs;
  RxString orderTitle = "Orders History".tr.obs;
  RxBool isLoading = true.obs;
  Rx<UserModel> userModel = UserModel().obs;
  RxList<AddAddressModel> addressList = <AddAddressModel>[].obs;
  RxList<OrderModel> bookingList = <OrderModel>[].obs;
  RxInt totalOrders = 0.obs;

  /// Drives the section shown below the KPI tiles:
  ///   0 → Orders, 1 → Transactions, 2 → Addresses.
  /// Updated when an admin taps one of the three KPI tiles.
  RxInt selectedTabIndex = 0.obs;
  Rx<TextEditingController> topUpAmountController = TextEditingController().obs;
  RxList<WalletTransactionModel> walletTransactionList = <WalletTransactionModel>[].obs;
  DateTime? startDate;
  DateTime? endDate;
  Rx<DateTimeRange> selectedDateRange = (DateTimeRange(
          start: DateTime(DateTime.now().year, DateTime.now().month - 5, 1), end: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 23, 59, 59, 999)))
      .obs;
  RxString selectedOrderStatus = "All".obs;
  RxString selectedOrderStatusForData = "All".obs;
  RxList<OrderModel> currentPageBooking = <OrderModel>[].obs;

  //PDF Range
  DateTime? startDateForPdf;
  DateTime? endDateForPdf;
  Rx<DateTimeRange> selectedDateRangeForPdf =
      (DateTimeRange(start: DateTime(DateTime.now().year, DateTime.january, 1), end: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 23, 59, 0, 0))).obs;
  RxBool isCustomVisible = false.obs;
  Rx<TextEditingController> dateRangeController = TextEditingController().obs;
  List<OrderModel> selectedOrderList = [];
  List<String> dateOption = ["All", "Last Month", "Last 6 Months", "Last Year", "Custom"];
  RxString selectedFilterBookingStatus = "All".obs;
  RxBool isHistoryDownload = false.obs;
  RxString selectedFilterBookingCabStatus = "All".obs;
  RxString selectedDateOption = "All".obs;

  List<String> orderStatus = [
    "All",
    "Pending",
    "Accepted",
    "Rejected",
    "Cancelled",
    "Complete",
    "Order On Ready",
    "Driver Assigned",
    "Driver Accepted",
    "Driver Rejected",
    "Driver Picked",
  ];

  // Order Pagination
  var currentPage = 1.obs;
  var startIndex = 1.obs;
  var endIndex = 1.obs;
  var totalPage = 1.obs;
  RxString totalItemPerPage = '0'.obs;

  // RxList<OrderModel> currentPageOrders = <OrderModel>[].obs;

  // Wallet Pagination
  var walletCurrentPage = 1.obs;
  var walletStartIndex = 1.obs;
  var walletEndIndex = 1.obs;
  var walletTotalPage = 1.obs;
  RxString walletTotalItemPerPage = '0'.obs;
  RxList<WalletTransactionModel> currentPageWalletTransactions = <WalletTransactionModel>[].obs;

  // Address Pagination
  var addressCurrentPage = 1.obs;
  var addressStartIndex = 1.obs;
  var addressEndIndex = 1.obs;
  var addressTotalPage = 1.obs;
  RxString addressTotalItemPerPage = '0'.obs;
  RxList<AddAddressModel> currentPageAddressTransactions = <AddAddressModel>[].obs;

  @override
  void onInit() {
    totalItemPerPage.value = Constant.numOfPageIemList.first;
    walletTotalItemPerPage.value = Constant.numOfPageIemList.first;
    addressTotalItemPerPage.value = Constant.numOfPageIemList.first;
    // Keep the loader visible until getArgument() finishes its async work —
    // it flips isLoading=false in its finally block, so the view never
    // flashes "N/A" before the customer data lands.
    isLoading.value = true;
    getArgument();
    super.onInit();
  }

  Future<void> getArgument() async {
    try {
      final String userId = Get.parameters['userId']!;

      // Step 1: load the customer profile first — the rest of the page
      // (addresses, orders, wallet) all key off `userModel.value.id`.
      final UserModel? user = await FireStoreUtils.getCustomerByCustomerID(userId);
      if (user == null) {
        log("Customer $userId not found.");
        return;
      }
      userModel.value = user;
      addressList.value = userModel.value.addAddresses ?? [];
      setAddressPagination(addressTotalItemPerPage.value);

      // Step 2: fan out the independent secondary fetches in parallel so
      // the loader lifts as soon as the slowest one finishes — rather than
      // waiting for wallet → count → first-page-of-orders sequentially.
      await Future.wait<void>([
        getWalletTransaction(),
        _loadOrdersFirstPage(),
      ]);
    } catch (e, stack) {
      log("Error fetching customer detail: $e", stackTrace: stack);
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetches the total order count then the first page of orders for the
  /// customer. Kept private so `getArgument` can run it in parallel with
  /// `getWalletTransaction` via `Future.wait`.
  Future<void> _loadOrdersFirstPage() async {
    totalOrders.value = await FireStoreUtils.countOrdersByCustomerId(userModel.value.id.toString());
    await getOrders();
  }

  Future<void> getOrders() async {
    currentPage.value = 1;
    await setPaginationForOrder(totalItemPerPage.value);
  }

  Future<void> removeOrder(OrderModel orderModel) async {
    await FirebaseFirestore.instance.collection(CollectionName.orders).doc(orderModel.id).delete().then((value) {
      ShowToastDialog.successToast("Order deleted.".tr);
    }).catchError((error) {
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    });
  }

  Future<void> getWalletTransaction() async {
    await FireStoreUtils.getWalletTransactionByUserId(
      type: "user",
      userId: userModel.value.id.toString(),
    ).then((value) {
      walletTransactionList.value = value;
      setWalletPagination(walletTotalItemPerPage.value);
    }).catchError((error) {
      log("Error fetching wallet transactions: $error");
      ShowToastDialog.errorToast("Failed to fetch wallet transactions".tr);
    });
  }

  Future<void> completeTopUp(String transactionId) async {
    final enteredAmount = double.tryParse(topUpAmountController.value.text.trim()) ?? 0;
    if (enteredAmount <= 0) {
      ShowToastDialog.errorToast("Please enter a valid amount.".tr);
      return;
    }
    Constant.waitingLoader();
    WalletTransactionModel walletTransactionModel = WalletTransactionModel(
      id: Constant.getUuid(),
      amount: topUpAmountController.value.text,
      createdDate: Timestamp.now(),
      userId: userModel.value.id,
      transactionId: transactionId,
      paymentType: "admin",
      note: "Wallet Top up by admin",
      type: "user",
      isCredit: true,
    );
    await FireStoreUtils.addWalletTransaction(walletTransactionModel).then((value) {
      if (value == true) {
        FireStoreUtils.updateUserWallet(
          amount: topUpAmountController.value.text,
          userId: userModel.value.id.toString(),
        ).then((value) async {
          if (value == true) {
            Get.back();
            String formattedAmount = Constant.amountShow(amount: topUpAmountController.value.text);
            ShowToastDialog.successToast("$formattedAmount has been added to the wallet.".tr);
            userModel.value = (await FireStoreUtils.getCustomerByCustomerID(userModel.value.id.toString()))!;
            getWalletTransaction();
            Map<String, dynamic> payLoad = <String, dynamic>{
              "orderId": "",
              'customerId': userModel.value.id.toString(),
              'senderId': FireStoreUtils.getCurrentUid(),
              'type': 'wallet-topup',
              'userType': Constant.user
            };
            if (userModel.value.fcmToken != null && userModel.value.fcmToken!.isNotEmpty) {
              await SendNotification.sendOneNotification(
                isSaveNotification: true,
                isNewOrder: false,
                token: userModel.value.fcmToken.toString(),
                title: "Wallet Top-Up Successful",
                body: "${Constant.amountShow(amount: topUpAmountController.value.text)} has been successfully added to your wallet by the Admin.",
                payload: payLoad,
              );
            }
            topUpAmountController.value.clear();
          } else {
            log("Failed to update wallet");
          }
        });
      }
    }).catchError((error) {
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    });
  }

  // // Orders Pagination
  // int pageOrdersValue(String data) {
  //   if (data == 'All') {
  //     return bookingList.length;
  //   } else {
  //     return int.parse(data);
  //   }
  // }
  //
  // Future<void> setOrdersPagination(String page) async {
  //   totalItemPerPage.value = page;
  //   int itemPerPage = pageOrdersValue(page);
  //   totalPage.value = (bookingList.length / itemPerPage).ceil();
  //   startIndex.value = (currentPage.value - 1) * itemPerPage;
  //   endIndex.value = (currentPage.value * itemPerPage) > bookingList.length ? bookingList.length : (currentPage.value * itemPerPage);
  //   if (endIndex.value < startIndex.value) {
  //     currentPage.value = 1;
  //     setOrdersPagination(page);
  //   } else {
  //     currentPageOrders.value = bookingList.sublist(startIndex.value, endIndex.value);
  //   }
  // }

  // Wallet Transaction Pagination
  int pageWalletValue(String data) {
    if (data == 'All') {
      return walletTransactionList.length;
    } else {
      return int.parse(data);
    }
  }

  Future<void> setWalletPagination(String page) async {
    walletTotalItemPerPage.value = page;
    int itemPerPage = pageWalletValue(page);
    walletTotalPage.value = (walletTransactionList.length / itemPerPage).ceil();
    walletStartIndex.value = (walletCurrentPage.value - 1) * itemPerPage;
    walletEndIndex.value = (walletCurrentPage.value * itemPerPage) > walletTransactionList.length ? walletTransactionList.length : (walletCurrentPage.value * itemPerPage);
    if (walletEndIndex.value < walletStartIndex.value) {
      walletCurrentPage.value = 1;
      setWalletPagination(page);
    } else {
      currentPageWalletTransactions.value = walletTransactionList.sublist(walletStartIndex.value, walletEndIndex.value);
    }
  }

  // Address Pagination
  int pageAddressValue(String data) {
    if (data == 'All') {
      return addressList.length;
    } else {
      return int.parse(data);
    }
  }

  Future<void> setAddressPagination(String page) async {
    addressTotalItemPerPage.value = page;
    int itemPerPage = pageAddressValue(page);
    addressTotalPage.value = (addressList.length / itemPerPage).ceil();
    addressStartIndex.value = (addressCurrentPage.value - 1) * itemPerPage;
    addressEndIndex.value = (addressCurrentPage.value * itemPerPage) > addressList.length ? addressList.length : (addressCurrentPage.value * itemPerPage);
    if (addressEndIndex.value < addressStartIndex.value) {
      addressCurrentPage.value = 1;
      setAddressPagination(page);
    } else {
      currentPageAddressTransactions.value = addressList.sublist(addressStartIndex.value, addressEndIndex.value);
    }
  }

  Future<void> getOrderDataByOrderStatus() async {
    if (selectedOrderStatus.value == "All") {
      selectedOrderStatusForData.value = "All";
      await FireStoreUtils.countOrdersByCustomerId(userModel.value.id.toString());
      await setPaginationForOrder(totalItemPerPage.value);
      return;
    } else if (selectedOrderStatus.value == "Pending") {
      selectedOrderStatusForData.value = OrderStatus.orderPending;
    } else if (selectedOrderStatus.value == "Accepted") {
      selectedOrderStatusForData.value = OrderStatus.orderAccepted;
    } else if (selectedOrderStatus.value == "Rejected") {
      selectedOrderStatusForData.value = OrderStatus.orderRejected;
    } else if (selectedOrderStatus.value == "Cancelled") {
      selectedOrderStatusForData.value = OrderStatus.orderCancel;
    } else if (selectedOrderStatus.value == "Complete") {
      selectedOrderStatusForData.value = OrderStatus.orderComplete;
    } else if (selectedOrderStatus.value == "Order On Ready") {
      selectedOrderStatusForData.value = OrderStatus.orderOnReady;
    } else if (selectedOrderStatus.value == "Driver Assigned") {
      selectedOrderStatusForData.value = OrderStatus.driverAssigned;
    } else if (selectedOrderStatus.value == "Driver Accepted") {
      selectedOrderStatusForData.value = OrderStatus.driverAccepted;
    } else if (selectedOrderStatus.value == "Driver Rejected") {
      selectedOrderStatusForData.value = OrderStatus.driverRejected;
    } else if (selectedOrderStatus.value == "Driver Picked") {
      selectedOrderStatusForData.value = OrderStatus.driverPickup;
    }
    await FireStoreUtils.countStatusWiseUserOrder(selectedOrderStatusForData.value, selectedDateRange.value, userModel.value.id.toString());
    await setPaginationForOrder(totalItemPerPage.value);
  }

  Future<void> setPaginationForOrder(String page) async {
    totalItemPerPage.value = page;
    int itemPerPage = pageValueForOrder(page);
    totalPage.value = (Constant.userOrderLength! / itemPerPage).ceil();
    startIndex.value = (currentPage.value - 1) * itemPerPage;
    endIndex.value = (currentPage.value * itemPerPage) > Constant.userOrderLength! ? Constant.userOrderLength! : (currentPage.value * itemPerPage);
    if (endIndex.value < startIndex.value) {
      currentPage.value = 1;
      await setPaginationForOrder(page);
    } else {
      try {
        List<OrderModel> currentPageBookingData =
            await FireStoreUtils.getUserOrder(currentPage.value, itemPerPage, selectedOrderStatusForData.value, selectedDateRange.value, userModel.value.id.toString());
        currentPageBooking.value = currentPageBookingData;
      } catch (error) {
        log(error.toString());
      }
    }
    update();
  }

  int pageValueForOrder(String data) {
    if (data == 'All') {
      return Constant.userOrderLength!;
    } else {
      return int.parse(data);
    }
  }

  Future<void> downloadCabBookingPdf(BuildContext context) async {
    if (selectedFilterBookingStatus.value == "Rejected") {
      selectedFilterBookingCabStatus.value = "order_rejected";
    } else if (selectedFilterBookingStatus.value == "Complete") {
      selectedFilterBookingCabStatus.value = "order_complete";
    } else if (selectedFilterBookingStatus.value == "Cancelled") {
      selectedFilterBookingCabStatus.value = 'order_cancel';
    } else if (selectedFilterBookingStatus.value == "Accepted") {
      selectedFilterBookingCabStatus.value = 'order_accepted';
    } else if (selectedFilterBookingStatus.value == "OnGoing") {
      selectedFilterBookingCabStatus.value = 'booking_ongoing';
    } else if (selectedFilterBookingStatus.value == "Order On Ready") {
      selectedFilterBookingCabStatus.value = 'order_on_ready';
    } else if (selectedFilterBookingStatus.value == "Pending") {
      selectedFilterBookingCabStatus.value = 'order_pending';
    } else {
      selectedFilterBookingCabStatus.value = "All";
    }

    isHistoryDownload(true);
    selectedOrderList = await FireStoreUtils.dataForOrdersPdfFromCustomer(
        selectedDateRangeForPdf.value, selectedFilterBookingCabStatus.value, userModel.value.id.toString(), selectedDateOption.value);
    await generateOrdersExcelWeb(selectedOrderList, selectedDateRangeForPdf.value);
    isHistoryDownload(false);
    Navigator.pop(context);
  }
}

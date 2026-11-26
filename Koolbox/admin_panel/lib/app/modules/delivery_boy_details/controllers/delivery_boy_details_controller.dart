// ignore_for_file: depend_on_referenced_packages

import 'dart:developer';

import 'package:admin_panel/app/constant/order_status.dart';
import 'package:admin_panel/app/constant/send_notification.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/driver_user_model.dart';
import 'package:admin_panel/app/models/order_model.dart';
import 'package:admin_panel/app/models/wallet_transaction_model.dart';
import 'package:admin_panel/app/pdf_generate/generate_pdf_order.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../constant/collection_name.dart';
import '../../../constant/constants.dart';
import '../../../models/payout_request_model.dart';
import '../../../utils/fire_store_utils.dart';

class DeliveryBoyDetailsController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();

  RxString title = "Delivery Boy Detail".tr.obs;
  RxString transactionTitle = "Wallet Transaction".tr.obs;
  RxString orderWidgetTitle = "Orders History".tr.obs;
  RxString bankTitle = "Bank Accounts".tr.obs;
  RxString withdrawTitle = "Withdraw Requests".tr.obs;

  /// Loader gates the profile / KPI / tabs section. Stays true until
  /// `getArgument()` finishes its parallel fetches in the finally block.
  RxBool isLoading = true.obs;

  Rx<DriverUserModel> driverModel = DriverUserModel().obs;
  Rx<TextEditingController> topUpAmountController = TextEditingController().obs;

  RxList<OrderModel> ordersList = <OrderModel>[].obs;
  RxList<OrderModel> currentPageOrder = <OrderModel>[].obs;
  RxList<WalletTransactionModel> walletTransactionList = <WalletTransactionModel>[].obs;
  RxList<BankDetailsModel> bankDetailsList = <BankDetailsModel>[].obs;
  RxList<WithdrawModel> withdrawRequestList = <WithdrawModel>[].obs;

  RxInt totalOrders = 0.obs;

  /// Drives the section shown below the KPI tiles:
  ///   0 → Orders, 1 → Wallet Transactions, 2 → Bank Accounts,
  ///   3 → Withdraw Requests.
  /// Updated when an admin taps one of the switcher tiles.
  RxInt selectedTabIndex = 0.obs;

  // ----- Order state -----
  RxString totalItemPerPage = '0'.obs;
  var currentPage = 1.obs;
  var startIndex = 1.obs;
  var endIndex = 1.obs;
  var totalPage = 1.obs;

  RxString selectedOrderStatus = "All".obs;
  RxString selectedOrderStatusForData = "All".obs;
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

  Rx<TextEditingController> dateRangeController = TextEditingController().obs;
  RxString selectedDateOption = "All".obs;
  DateTime? startDate;
  DateTime? endDate;
  DateTime? startDateForPdf;
  DateTime? endDateForPdf;
  Rx<DateTimeRange> selectedDateRangeForPdf = (DateTimeRange(
    start: DateTime(DateTime.now().year, DateTime.january, 1),
    end: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 23, 59, 0, 0),
  )).obs;
  RxBool isCustomVisible = false.obs;
  List<String> dateOption = ["All", "Last Month", "Last 6 Months", "Last Year", "Custom"];
  RxString selectedFilterBookingStatus = "All".obs;
  RxBool isHistoryDownload = false.obs;
  List<OrderModel> selectedOrderList = [];
  RxString selectedFilterBookingCabStatus = "All".obs;
  Rx<DateTimeRange> selectedDateRange = (DateTimeRange(
    start: DateTime(DateTime.now().year, DateTime.now().month - 5, 1),
    end: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 23, 59, 59, 999),
  )).obs;

  // ----- Wallet pagination -----
  var walletCurrentPage = 1.obs;
  var walletStartIndex = 1.obs;
  var walletEndIndex = 1.obs;
  var walletTotalPage = 1.obs;
  RxString walletTotalItemPerPage = '0'.obs;
  RxList<WalletTransactionModel> currentPageWalletTransactions = <WalletTransactionModel>[].obs;

  // ----- Bank-details pagination (client-side — list size per driver
  //       is small enough that one fetch + in-memory paging is simplest).
  var bankCurrentPage = 1.obs;
  var bankStartIndex = 1.obs;
  var bankEndIndex = 1.obs;
  var bankTotalPage = 1.obs;
  RxString bankTotalItemPerPage = '0'.obs;
  RxList<BankDetailsModel> currentPageBankDetails = <BankDetailsModel>[].obs;

  // ----- Withdraw-request pagination (client-side, same reasoning).
  var withdrawCurrentPage = 1.obs;
  var withdrawStartIndex = 1.obs;
  var withdrawEndIndex = 1.obs;
  var withdrawTotalPage = 1.obs;
  RxString withdrawTotalItemPerPage = '0'.obs;
  RxList<WithdrawModel> currentPageWithdrawRequests = <WithdrawModel>[].obs;

  @override
  void onInit() {
    totalItemPerPage.value = Constant.numOfPageIemList.first;
    walletTotalItemPerPage.value = Constant.numOfPageIemList.first;
    bankTotalItemPerPage.value = Constant.numOfPageIemList.first;
    withdrawTotalItemPerPage.value = Constant.numOfPageIemList.first;
    // Loader stays visible until getArgument() finishes — it sets
    // isLoading=false in its finally block, so the view never flashes
    // empty profile fields before the driver data lands.
    isLoading.value = true;
    getArgument();
    super.onInit();
  }

  Future<void> getArgument() async {
    try {
      final String driverId = Get.parameters['driverId']!;

      // Step 1: load the driver profile first — orders / wallet / bank
      // details all key off `driverModel.value.driverId`.
      final DriverUserModel? driver = await FireStoreUtils.getDriverByDriverID(driverId);
      if (driver == null) {
        log("Driver $driverId not found.");
        return;
      }
      driverModel.value = driver;

      // Step 2: fan out the independent secondary fetches in parallel
      // so the loader lifts as soon as the slowest one finishes —
      // rather than waiting orders → wallet → bank → withdraws
      // sequentially.
      await Future.wait<void>([
        _loadOrdersFirstPage(),
        getWalletTransaction(),
        getBankDetails(),
        getWithdrawRequests(),
      ]);
    } catch (e, stack) {
      log("Error fetching delivery-boy detail: $e", stackTrace: stack);
    } finally {
      isLoading.value = false;
    }
  }

  /// Counts the driver's orders, then fetches the first page. Kept
  /// private so `getArgument` can run it in parallel with the wallet
  /// + bank fetches via `Future.wait`.
  Future<void> _loadOrdersFirstPage() async {
    totalOrders.value = await FireStoreUtils.countDriverOrders(driverModel.value.driverId.toString());
    await setPagination(totalItemPerPage.value);
  }

  Future<void> getOrders() async {
    currentPage.value = 1;
    await setPagination(totalItemPerPage.value);
  }

  Future<void> setPagination(String page) async {
    totalItemPerPage.value = page;
    final int itemPerPage = pageValue(page);
    totalPage.value = (Constant.driverOrderLength! / itemPerPage).ceil();
    startIndex.value = (currentPage.value - 1) * itemPerPage;
    endIndex.value = (currentPage.value * itemPerPage) > Constant.driverOrderLength!
        ? Constant.driverOrderLength!
        : (currentPage.value * itemPerPage);
    if (endIndex.value < startIndex.value) {
      currentPage.value = 1;
      setPagination(page);
    } else {
      try {
        final List<OrderModel> currentPageBookingData = await FireStoreUtils.getDriverOrders(
          currentPage.value,
          itemPerPage,
          selectedOrderStatusForData.value,
          selectedDateRange.value,
          driverModel.value.driverId.toString(),
        );
        currentPageOrder.value = currentPageBookingData;
      } catch (error) {
        log(error.toString());
      }
    }
    update();
  }

  int pageValue(String data) {
    if (data == 'All') return Constant.driverOrderLength!;
    return int.parse(data);
  }

  Future<void> getOrderDataByOrderStatus() async {
    if (selectedOrderStatus.value == "All") {
      selectedOrderStatusForData.value = "All";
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
    await FireStoreUtils.countStatusWiseOrderDriver(
      status: selectedOrderStatusForData.value,
      dateTimeRange: selectedDateRange.value,
      driverId: driverModel.value.driverId.toString(),
    );
    await setPagination(totalItemPerPage.value);
  }

  Future<void> removeOrder(OrderModel bookingModel) async {
    await FirebaseFirestore.instance.collection(CollectionName.orders).doc(bookingModel.id).delete().then((value) {
      ShowToastDialog.successToast("Order deleted.".tr);
    }).catchError((error) {
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    });
  }

  Future<void> completeTopUp(String transactionId) async {
    final enteredAmount = double.tryParse(topUpAmountController.value.text.trim()) ?? 0;
    if (enteredAmount <= 0) {
      ShowToastDialog.errorToast("Please enter a valid amount.".tr);
      return;
    }
    Constant.waitingLoader();
    final WalletTransactionModel walletTransactionModel = WalletTransactionModel(
      id: Constant.getUuid(),
      amount: topUpAmountController.value.text,
      createdDate: Timestamp.now(),
      userId: driverModel.value.driverId,
      transactionId: transactionId,
      paymentType: "admin",
      note: "Wallet Top up by admin",
      type: "driver",
      isCredit: true,
    );
    await FireStoreUtils.addWalletTransaction(walletTransactionModel).then((value) {
      if (value == true) {
        FireStoreUtils.updateDriverWallet(
          amount: topUpAmountController.value.text,
          userId: driverModel.value.driverId.toString(),
        ).then((value) async {
          if (value == true) {
            Get.back();
            final String formattedAmount = Constant.amountShow(amount: topUpAmountController.value.text);
            ShowToastDialog.successToast("$formattedAmount has been added to the wallet.".tr);
            driverModel.value =
                (await FireStoreUtils.getDriverByDriverID(driverModel.value.driverId.toString()))!;
            getWalletTransaction();
            final Map<String, dynamic> payLoad = <String, dynamic>{
              "orderId": "",
              'driverId': driverModel.value.driverId.toString(),
              'senderId': FireStoreUtils.getCurrentUid(),
              'type': 'wallet-topup',
              'userType': Constant.driver
            };
            if (driverModel.value.fcmToken != null && driverModel.value.fcmToken!.isNotEmpty) {
              await SendNotification.sendOneNotification(
                isSaveNotification: true,
                isNewOrder: false,
                token: driverModel.value.fcmToken.toString(),
                title: "Wallet Top-Up Successful",
                body:
                    "${Constant.amountShow(amount: topUpAmountController.value.text)} has been successfully added to your wallet by the Admin.",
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

  Future<void> getWalletTransaction() async {
    await FireStoreUtils.getWalletTransactionByUserId(
      type: "driver",
      userId: driverModel.value.driverId.toString(),
    ).then((value) {
      walletTransactionList.value = value;
      setWalletPagination(walletTotalItemPerPage.value);
    }).catchError((error) {
      log("Error fetching wallet transactions: $error");
      ShowToastDialog.errorToast("Failed to fetch wallet transactions".tr);
    });
  }

  Future<void> getBankDetails() async {
    await FireStoreUtils.getBankDetailsByUserId(driverModel.value.driverId.toString()).then((value) {
      bankDetailsList.value = value;
      setBankPagination(bankTotalItemPerPage.value);
    }).catchError((error) {
      log("Error fetching bank details: $error");
      ShowToastDialog.errorToast("Failed to fetch bank details".tr);
    });
  }

  Future<void> getWithdrawRequests() async {
    try {
      final list =
          await FireStoreUtils.getWithdrawRequestsByDriverId(driverModel.value.driverId.toString());
      withdrawRequestList.value = list;
      setWithdrawPagination(withdrawTotalItemPerPage.value);
    } catch (e) {
      log("Error fetching withdraw requests: $e");
    }
  }

  // ---------------------------------------------------------------------
  //  Pagination helpers
  // ---------------------------------------------------------------------

  int pageWalletValue(String data) {
    if (data == 'All') return walletTransactionList.length;
    return int.parse(data);
  }

  Future<void> setWalletPagination(String page) async {
    walletTotalItemPerPage.value = page;
    final int itemPerPage = pageWalletValue(page);
    if (itemPerPage <= 0) {
      currentPageWalletTransactions.value = walletTransactionList.toList();
      walletTotalPage.value = 1;
      walletStartIndex.value = 0;
      walletEndIndex.value = walletTransactionList.length;
      return;
    }
    walletTotalPage.value = (walletTransactionList.length / itemPerPage).ceil();
    walletStartIndex.value = (walletCurrentPage.value - 1) * itemPerPage;
    walletEndIndex.value = (walletCurrentPage.value * itemPerPage) > walletTransactionList.length
        ? walletTransactionList.length
        : (walletCurrentPage.value * itemPerPage);
    if (walletEndIndex.value < walletStartIndex.value) {
      walletCurrentPage.value = 1;
      setWalletPagination(page);
    } else {
      currentPageWalletTransactions.value =
          walletTransactionList.sublist(walletStartIndex.value, walletEndIndex.value);
    }
  }

  int pageBankValue(String data) {
    if (data == 'All') return bankDetailsList.length;
    return int.parse(data);
  }

  Future<void> setBankPagination(String page) async {
    bankTotalItemPerPage.value = page;
    final int itemPerPage = pageBankValue(page);
    if (itemPerPage <= 0) {
      currentPageBankDetails.value = bankDetailsList.toList();
      bankTotalPage.value = 1;
      bankStartIndex.value = 0;
      bankEndIndex.value = bankDetailsList.length;
      return;
    }
    bankTotalPage.value = (bankDetailsList.length / itemPerPage).ceil();
    bankStartIndex.value = (bankCurrentPage.value - 1) * itemPerPage;
    bankEndIndex.value = (bankCurrentPage.value * itemPerPage) > bankDetailsList.length
        ? bankDetailsList.length
        : (bankCurrentPage.value * itemPerPage);
    if (bankEndIndex.value < bankStartIndex.value) {
      bankCurrentPage.value = 1;
      setBankPagination(page);
    } else {
      currentPageBankDetails.value = bankDetailsList.sublist(bankStartIndex.value, bankEndIndex.value);
    }
  }

  int pageWithdrawValue(String data) {
    if (data == 'All') return withdrawRequestList.length;
    return int.parse(data);
  }

  Future<void> setWithdrawPagination(String page) async {
    withdrawTotalItemPerPage.value = page;
    final int itemPerPage = pageWithdrawValue(page);
    if (itemPerPage <= 0) {
      currentPageWithdrawRequests.value = withdrawRequestList.toList();
      withdrawTotalPage.value = 1;
      withdrawStartIndex.value = 0;
      withdrawEndIndex.value = withdrawRequestList.length;
      return;
    }
    withdrawTotalPage.value = (withdrawRequestList.length / itemPerPage).ceil();
    withdrawStartIndex.value = (withdrawCurrentPage.value - 1) * itemPerPage;
    withdrawEndIndex.value = (withdrawCurrentPage.value * itemPerPage) > withdrawRequestList.length
        ? withdrawRequestList.length
        : (withdrawCurrentPage.value * itemPerPage);
    if (withdrawEndIndex.value < withdrawStartIndex.value) {
      withdrawCurrentPage.value = 1;
      setWithdrawPagination(page);
    } else {
      currentPageWithdrawRequests.value =
          withdrawRequestList.sublist(withdrawStartIndex.value, withdrawEndIndex.value);
    }
  }

  Future<void> downloadOrderBookingPdf(BuildContext context) async {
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
    selectedOrderList = await FireStoreUtils.dataForOrdersPdfFromDriver(
      selectedDateRangeForPdf.value,
      selectedFilterBookingCabStatus.value,
      driverModel.value.driverId.toString(),
      selectedDateOption.value,
    );
    await generateOrdersExcelWeb(selectedOrderList, selectedDateRangeForPdf.value);
    isHistoryDownload(false);
    Navigator.pop(context);
  }
}

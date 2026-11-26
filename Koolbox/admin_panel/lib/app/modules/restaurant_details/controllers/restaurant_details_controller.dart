// ignore_for_file: use_build_context_synchronously, depend_on_referenced_packages

import 'dart:developer';

import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/order_status.dart';
import 'package:admin_panel/app/constant/send_notification.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/order_model.dart';
import 'package:admin_panel/app/models/vendor_model.dart';
import 'package:admin_panel/app/models/wallet_transaction_model.dart';
import 'package:admin_panel/app/pdf_generate/generate_pdf_order.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../models/owner_model.dart';

class RestaurantDetailsController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();

  RxString title = "Restaurant Details".tr.obs;
  RxString orderTitle = "Orders History".tr.obs;
  RxString transactionTitle = "Wallet Transaction".tr.obs;

  /// Loader gates the profile / KPI / tabs section. Stays true until
  /// `getArguments()` finishes its parallel fetches in the finally block.
  RxBool isLoading = true.obs;

  Rx<VendorModel> restaurantModel = VendorModel().obs;
  Rx<OwnerModel> ownerModel = OwnerModel().obs;
  RxList<OrderModel> ordersList = <OrderModel>[].obs;
  RxList<WalletTransactionModel> walletTransactionList = <WalletTransactionModel>[].obs;
  Rx<TextEditingController> topUpAmountController = TextEditingController().obs;

  RxDouble totalRestaurantEarnings = 0.0.obs;

  /// Drives the section shown below the KPI tiles:
  ///   0 → Orders, 1 → Items, 2 → Reviews, 3 → Wallet.
  RxInt selectedTabIndex = 0.obs;

  // -------------- Order state --------------
  RxString totalItemPerPage = '0'.obs;
  var currentPage = 1.obs;
  var startIndex = 1.obs;
  var endIndex = 1.obs;
  var totalPage = 1.obs;
  RxList<OrderModel> currentPageBooking = <OrderModel>[].obs;
  RxList<OrderModel> allOrderList = <OrderModel>[].obs;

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
  RxString selectedFilterBookingCabStatus = "All".obs;
  Rx<DateTimeRange> selectedDateRange = (DateTimeRange(
    start: DateTime(DateTime.now().year, DateTime.now().month - 5, 1),
    end: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 23, 59, 59, 999),
  )).obs;

  // -------------- Wallet pagination --------------
  var walletCurrentPage = 1.obs;
  var walletStartIndex = 1.obs;
  var walletEndIndex = 1.obs;
  var walletTotalPage = 1.obs;
  RxString walletTotalItemPerPage = '0'.obs;
  RxList<WalletTransactionModel> currentPageWalletTransactions = <WalletTransactionModel>[].obs;

  @override
  void onInit() {
    totalItemPerPage.value = Constant.numOfPageIemList.first;
    walletTotalItemPerPage.value = Constant.numOfPageIemList.first;
    // Loader stays visible until getArguments() finishes — it sets
    // isLoading=false in its finally block, so the view never flashes
    // empty profile fields before the restaurant data lands.
    isLoading.value = true;
    getArguments();
    super.onInit();
  }

  Future<void> getArguments() async {
    try {
      final String restaurantId = Get.parameters['restaurantId']!;

      // Step 1: load the restaurant first — orders / wallet / counts
      // all key off `restaurantModel.value.id`.
      final VendorModel? restaurant = await FireStoreUtils.getRestaurantByRestaurantId(restaurantId);
      if (restaurant == null) {
        log("Restaurant $restaurantId not found.");
        return;
      }
      restaurantModel.value = restaurant;

      // Step 2: fan out the independent secondary fetches in parallel
      // so the loader lifts as soon as the slowest one finishes.
      await Future.wait<void>([
        _loadOwner(),
        _loadOrdersAndCounts(),
        getWalletTransaction(),
      ]);
    } catch (e, stack) {
      log("Error fetching restaurant detail: $e", stackTrace: stack);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadOwner() async {
    try {
      final owner = await FireStoreUtils.getOwnerByOwnerId(restaurantModel.value.ownerId.toString());
      if (owner != null) {
        ownerModel.value = owner;
      } else {
        log("Owner not found for restaurant ${restaurantModel.value.id}");
      }
    } catch (e) {
      log("Error fetching owner: $e");
    }
  }

  /// Bundles the four order-related fetches the overview / KPI tiles
  /// need: completed-orders list (for the earnings calculation), the
  /// three counts, and the first page of the orders table.
  Future<void> _loadOrdersAndCounts() async {
    try {
      // Fire the four independent reads in parallel — they don't need
      // each other's results.
      await Future.wait<void>([
        FireStoreUtils.getCompletedOrder(restaurantModel.value.id.toString())
            .then((value) => allOrderList.value = value),
        FireStoreUtils.countRestaurantOrders(restaurantModel.value.id.toString()),
        FireStoreUtils.countRestaurantProducts(restaurantModel.value.id.toString()),
        FireStoreUtils.countRestaurantReview(restaurantModel.value.id.toString()),
      ]);
      _calculateTotalEarnings();
      // Now seed the orders table — needs `Constant.restaurantOrderLength`,
      // which `countRestaurantOrders` populated above.
      await setPagination(totalItemPerPage.value);
    } catch (e) {
      log("Error fetching orders + counts: $e");
    }
  }

  void _calculateTotalEarnings() {
    totalRestaurantEarnings.value = 0;
    for (final booking in allOrderList) {
      if (booking.orderStatus == 'order_complete') {
        totalRestaurantEarnings.value += Constant.calculateFinalAmount(booking);
      }
    }
  }

  Future<void> getOrders() async {
    currentPage.value = 1;
    await setPagination(totalItemPerPage.value);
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
    await FireStoreUtils.countStatusWiseRestaurantOrder(
      selectedOrderStatusForData.value,
      selectedDateRange.value,
      restaurantModel.value.id.toString(),
    );
    currentPage.value = 1;
    await setPagination(totalItemPerPage.value);
  }

  Future<void> removeOrder(OrderModel orderModel) async {
    await FirebaseFirestore.instance.collection(CollectionName.orders).doc(orderModel.id).delete().then((value) {
      ShowToastDialog.successToast("Order deleted.".tr);
    }).catchError((error) {
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    });
  }

  Future<void> setPagination(String page) async {
    totalItemPerPage.value = page;
    final int itemPerPage = pageValue(page);
    totalPage.value = (Constant.restaurantOrderLength! / itemPerPage).ceil();
    startIndex.value = (currentPage.value - 1) * itemPerPage;
    endIndex.value = (currentPage.value * itemPerPage) > Constant.restaurantOrderLength!
        ? Constant.restaurantOrderLength!
        : (currentPage.value * itemPerPage);
    if (endIndex.value < startIndex.value) {
      currentPage.value = 1;
      setPagination(page);
    } else {
      try {
        final List<OrderModel> currentPageBookingData = await FireStoreUtils.getRestaurantOrders(
          currentPage.value,
          itemPerPage,
          selectedOrderStatusForData.value,
          selectedDateRange.value,
          restaurantModel.value.id.toString(),
        );
        currentPageBooking.value = currentPageBookingData;
      } catch (error) {
        log(error.toString());
      }
    }
    update();
  }

  int pageValue(String data) {
    if (data == 'All') return Constant.restaurantOrderLength!;
    return int.parse(data);
  }

  List<OrderModel> selectedOrderList = [];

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
    selectedOrderList = await FireStoreUtils.dataForOrdersPdfFromRestaurant(
      selectedDateRangeForPdf.value,
      selectedFilterBookingCabStatus.value,
      restaurantModel.value.id.toString(),
      selectedDateOption.value,
    );
    await generateOrdersExcelWeb(selectedOrderList, selectedDateRangeForPdf.value);
    isHistoryDownload(false);
    Navigator.pop(context);
  }

  Future<void> completeTopUp(String transactionId) async {
    final WalletTransactionModel walletTransactionModel = WalletTransactionModel(
      id: Constant.getUuid(),
      amount: topUpAmountController.value.text,
      createdDate: Timestamp.now(),
      userId: restaurantModel.value.ownerId,
      transactionId: transactionId,
      paymentType: "admin",
      note: "Wallet Top up by admin",
      type: "owner",
      isCredit: true,
    );
    await FireStoreUtils.addWalletTransaction(walletTransactionModel).then((value) {
      if (value == true) {
        FireStoreUtils.updateOwnerWallet(
          amount: topUpAmountController.value.text,
          userId: ownerModel.value.id.toString(),
        ).then((value) async {
          if (value == true) {
            Get.back();
            ShowToastDialog.successToast("Top Up Successful".tr);
            ownerModel.value = (await FireStoreUtils.getOwnerByOwnerId(ownerModel.value.id.toString()))!;
            getWalletTransaction();
            final Map<String, dynamic> payLoad = <String, dynamic>{
              "orderId": "",
              'ownerId': ownerModel.value.id.toString(),
              'senderId': FireStoreUtils.getCurrentUid(),
              'type': 'wallet-topup',
              'userType': Constant.restaurant,
            };
            if (ownerModel.value.fcmToken != null && ownerModel.value.fcmToken!.isNotEmpty) {
              await SendNotification.sendOneNotification(
                isSaveNotification: true,
                isNewOrder: false,
                token: ownerModel.value.fcmToken.toString(),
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
      type: "owner",
      userId: restaurantModel.value.ownerId.toString(),
    ).then((value) {
      walletTransactionList.value = value;
      setWalletPagination(walletTotalItemPerPage.value);
    }).catchError((error) {
      log("Error fetching wallet transactions: $error");
      ShowToastDialog.errorToast("Failed to fetch wallet transactions".tr);
    });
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
}

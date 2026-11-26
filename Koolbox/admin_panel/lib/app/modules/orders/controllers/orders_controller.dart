// ignore_for_file: body_might_complete_normally_catch_error, use_build_context_synchronously, depend_on_referenced_packages

import 'dart:developer';
import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/order_status.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/order_model.dart';
import 'package:admin_panel/app/models/driver_user_model.dart';
import 'package:admin_panel/app/models/owner_model.dart';
import 'package:admin_panel/app/models/vendor_model.dart';
import 'package:admin_panel/app/models/wallet_transaction_model.dart';
import 'package:admin_panel/app/pdf_generate/generate_pdf_order.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

class OrdersController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();
  RxString title = "Orders".tr.obs;
  RxString statusTitle = "Status Update".tr.obs;
  RxBool isLoading = true.obs;
  RxBool isDatePickerEnable = true.obs;
  var currentPage = 1.obs;
  var startIndex = 1.obs;
  var endIndex = 1.obs;
  var totalPage = 1.obs;
  RxList<OrderModel> currentPageBooking = <OrderModel>[].obs;
  Rx<TextEditingController> searchController = TextEditingController().obs;
  DateTime? startDate;
  DateTime? endDate;
  RxString selectedOrderStatus = "All".obs;
  RxString selectedOrderStatusForData = "All".obs;
  List<String> orderStatus = [
    "All",
    "Pending",
    "Complete",
    "Rejected",
    "Cancelled",
    "Accepted",
    "Order On Ready",
  ];

  Rx<TextEditingController> dateRangeController = TextEditingController().obs;
  DateTime? startDateForPdf;
  DateTime? endDateForPdf;
  Rx<DateTimeRange> selectedDateRangeForPdf =
      (DateTimeRange(start: DateTime(DateTime.now().year, DateTime.january, 1), end: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 23, 59, 0, 0))).obs;

  Rx<DateTimeRange> selectedDateRange = (DateTimeRange(
    start: DateTime(
      DateTime.now().year,
      DateTime.now().month - 5,
      1, // Start of the month
    ),
    end: DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
      23,
      59,
      59,
      999, // End of the day
    ),
  )).obs;

  RxString selectedDateOption = "All".obs;
  RxString selectedDateOptionForPdf = "All".obs;
  List<String> dateOption = ["All", "Last Month", "Last 6 Months", "Last Year", "Custom"];
  RxBool isCustomVisible = false.obs;
  RxList<DriverUserModel> allDriverList = <DriverUserModel>[].obs;
  Rx<DriverUserModel?> selectedDriver = Rx<DriverUserModel?>(DriverUserModel(driverId: 'All'));
  RxString driverId = "".obs;

  RxList<VendorModel> allRestaurantList = <VendorModel>[].obs;
  RxString restaurantId = "".obs;
  RxString selectedBookingStatusForData = "All".obs;
  RxString selectedFilterBookingStatus = "All".obs;
  RxString selectedFilterBookingCabStatus = "All".obs;
  RxBool isHistoryDownload = false.obs;

  RxString selectedStatus = "".obs; // Start empty
  List<String> orderStatusList = [
    OrderStatus.orderPending,
    OrderStatus.orderAccepted,
    OrderStatus.orderRejected,
    OrderStatus.orderOnReady,
    OrderStatus.driverAssigned,
    OrderStatus.driverAccepted,
    OrderStatus.driverRejected,
    OrderStatus.driverPickup,
    OrderStatus.orderComplete,
    OrderStatus.orderCancel,
  ];
  var minutes = 15.obs;
  Rx<DriverUserModel> filteredSelectDriver = DriverUserModel().obs;
  RxList<DriverUserModel> availableDriverList = <DriverUserModel>[].obs;

  //SelfDelivery Driver
  RxList<DriverUserModel> selfDeliveryDriverList = <DriverUserModel>[].obs;
  Rx<DriverUserModel> selectedSelfDeliveryDriver = DriverUserModel().obs;

  @override
  void onInit() {
    getData();
    super.onInit();
  }

  Future<void> getData() async {
    totalItemPerPage.value = Constant.numOfPageIemList.first;
    await getAllDriver();
    await getAllRestaurant();
    await getOrders();
    isLoading.value = false;
  }

  Future<void> getAllDriver() async {
    await FireStoreUtils.getAllDriver().then((value) {
      value.insert(0, DriverUserModel(driverId: "All", firstName: 'All Driver'));
      allDriverList.addAll(value);
      log("All driver list: ${allDriverList.length} drivers");
      return value;
    }).catchError((error) {
      log('==================> get error $error');
    });
  }

  Future<void> getAllRestaurant() async {
    await FireStoreUtils.getAllRestaurant().then((value) {
      value.insert(0, VendorModel(id: "All", vendorName: 'All Restaurant'));
      allRestaurantList.addAll(value);
      return value;
    }).catchError((error) {
      log('==================> get error $error');
    });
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
    selectedOrderList = await FireStoreUtils.dataForOrdersPdf(
        selectedDateRangeForPdf.value, selectedDriver.value!.driverId.toString(), selectedFilterBookingCabStatus.value, selectedDateOption.value);
    await generateOrdersExcelWeb(selectedOrderList, selectedDateRangeForPdf.value);
    isHistoryDownload(false);
    Navigator.pop(context);
  }

  Future<void> getOrderDataByOrderStatus() async {
    if (selectedOrderStatus.value == "Rejected") {
      selectedOrderStatusForData.value = OrderStatus.orderRejected;
      await FireStoreUtils.countStatusWiseBooking(
          driverId: driverId.value, status: selectedOrderStatusForData.value, dateTimeRange: selectedDateRange.value, restaurantId: restaurantId.value);
      await setPagination(totalItemPerPage.value);
    } else if (selectedOrderStatus.value == "DriverAccepted") {
      selectedOrderStatusForData.value = OrderStatus.driverAccepted;
      await FireStoreUtils.countStatusWiseBooking(
          driverId: driverId.value, status: selectedOrderStatusForData.value, dateTimeRange: selectedDateRange.value, restaurantId: restaurantId.value);
      await setPagination(totalItemPerPage.value);
    } else if (selectedOrderStatus.value == "Complete") {
      selectedOrderStatusForData.value = OrderStatus.orderComplete;
      await FireStoreUtils.countStatusWiseBooking(
          driverId: driverId.value, status: selectedOrderStatusForData.value, dateTimeRange: selectedDateRange.value, restaurantId: restaurantId.value);
      await setPagination(totalItemPerPage.value);
    } else if (selectedOrderStatus.value == "Cancelled") {
      selectedOrderStatusForData.value = OrderStatus.orderCancel;
      await FireStoreUtils.countStatusWiseBooking(
          driverId: driverId.value, status: selectedOrderStatusForData.value, dateTimeRange: selectedDateRange.value, restaurantId: restaurantId.value);
      await setPagination(totalItemPerPage.value);
    } else if (selectedOrderStatus.value == "Accepted") {
      selectedOrderStatusForData.value = OrderStatus.orderAccepted;
      await FireStoreUtils.countStatusWiseBooking(
          driverId: driverId.value, status: selectedOrderStatusForData.value, dateTimeRange: selectedDateRange.value, restaurantId: restaurantId.value);
      await setPagination(totalItemPerPage.value);
    } else if (selectedOrderStatus.value == "DriverPicked") {
      selectedOrderStatusForData.value = OrderStatus.driverPickup;
      await FireStoreUtils.countStatusWiseBooking(
          driverId: driverId.value, status: selectedOrderStatusForData.value, dateTimeRange: selectedDateRange.value, restaurantId: restaurantId.value);
      await setPagination(totalItemPerPage.value);
    } else if (selectedOrderStatus.value == "Order On Ready") {
      selectedOrderStatusForData.value = OrderStatus.orderOnReady;
      await FireStoreUtils.countStatusWiseBooking(
          driverId: driverId.value, status: selectedOrderStatusForData.value, dateTimeRange: selectedDateRange.value, restaurantId: restaurantId.value);
      await setPagination(totalItemPerPage.value);
    } else if (selectedOrderStatus.value == "Pending") {
      selectedOrderStatusForData.value = OrderStatus.orderPending;
      await FireStoreUtils.countStatusWiseBooking(
          driverId: driverId.value, dateTimeRange: selectedDateRange.value, status: selectedOrderStatusForData.value, restaurantId: restaurantId.value);
      await setPagination(totalItemPerPage.value);
    } else {
      selectedOrderStatusForData.value = "All";
      getOrders();
    }
  }

  Future<void> removeOrder(OrderModel orderModel) async {
    try {
      Constant.waitingLoader();
      if (orderModel.driverId != null && orderModel.driverId!.isNotEmpty) {
        await FirebaseFirestore.instance.collection(CollectionName.driver).doc(orderModel.driverId).update({"activeOrderIds": []});
      }
      await FirebaseFirestore.instance.collection(CollectionName.orders).doc(orderModel.id).delete();
      Get.back();
      ShowToastDialog.successToast("Order deleted successfully".tr);
      getOrders();
    } catch (e) {
      Get.back();
      ShowToastDialog.errorToast("Something went wrong".tr);
    }
  }

  Future<void> getOrders() async {
    await FireStoreUtils.countOrders();
    await setPagination(totalItemPerPage.value);
  }

  Future<void> setPagination(String page) async {
    totalItemPerPage.value = page;
    int itemPerPage = pageValue(page);
    totalPage.value = (Constant.orderLength! / itemPerPage).ceil();
    startIndex.value = (currentPage.value - 1) * itemPerPage;
    endIndex.value = (currentPage.value * itemPerPage) > Constant.orderLength! ? Constant.orderLength! : (currentPage.value * itemPerPage);
    if (endIndex.value < startIndex.value) {
      currentPage.value = 1;
      setPagination(page);
    } else {
      try {
        List<OrderModel> currentPageBookingData =
            await FireStoreUtils.getOrders(currentPage.value, itemPerPage, selectedOrderStatusForData.value, selectedDateRange.value, driverId.value, restaurantId.value);
        currentPageBooking.value = currentPageBookingData;
      } catch (error) {
        log(error.toString());
      }
    }
    update();
  }

  RxString totalItemPerPage = '0'.obs;

  int pageValue(String data) {
    if (data == 'All') {
      return Constant.orderLength!;
    } else {
      return int.parse(data);
    }
  }

  Future<void> completeOrder(OrderModel order) async {
    try {
      DriverUserModel? driverUserModel = await FireStoreUtils.getDriverByDriverID(order.driverId.toString());
      OwnerModel? ownerModel;
      await FireStoreUtils.getRestaurantByRestaurantId(order.vendorId.toString()).then(
        (value) async {
          if (value != null) {
            await FireStoreUtils.getOwnerByOwnerId(value.ownerId.toString()).then(
              (value) {
                if (value != null) {
                  ownerModel = value;
                }
              },
            );
          }
        },
      );
      log("addPaymentInWallet called");

      double orderSubTotalAmount = double.parse(order.subTotal!);
      double restaurantTaxAmount = 0.0;
      double packagingFee = double.tryParse(order.packagingFee ?? "0") ?? 0;
      double platformFee = double.tryParse(order.platFormFee ?? "0") ?? 0;
      double packagingTaxAmount = 0.0;
      double discountAmount = 0;

      double deliveryCharge = double.parse(order.deliveryCharge!);
      double deliveryTip = double.tryParse(order.deliveryTip ?? "0") ?? 0;
      double deliveryTaxAmount = 0.0;

      if (order.coupon != null && order.coupon!.isVendorOffer == true) {
        discountAmount = double.tryParse(order.discount ?? "0") ?? 0;
      }

      for (var taxModel in order.taxList!) {
        restaurantTaxAmount += double.parse(Constant.calculateTax(amount: orderSubTotalAmount.toString(), taxModel: taxModel).toString());
      }

      if (Constant.isDeliveryCharge == true && deliveryCharge > 0 && order.deliveryTaxList != null) {
        for (var taxModel in order.deliveryTaxList!) {
          deliveryTaxAmount += double.tryParse(Constant.calculateTax(amount: deliveryCharge.toString(), taxModel: taxModel).toString()) ?? 0.0;
        }
      } else {
        deliveryTaxAmount = 0.0;
      }

      if (order.packagingFee != null && order.packagingFee != "0.0" && order.packagingFee != "0") {
        for (var taxModel in order.packagingTaxList!) {
          packagingTaxAmount += double.parse(Constant.calculateTax(amount: packagingFee.toString(), taxModel: taxModel).toString());
        }
      }

      double ownerWalletTopAmount = (orderSubTotalAmount - discountAmount) + restaurantTaxAmount + packagingFee + packagingTaxAmount;

      // Owner Amount
      await FireStoreUtils.setWalletTransaction(
        WalletTransactionModel(
          id: Constant.getUuid(),
          amount: ownerWalletTopAmount.toStringAsFixed(2),
          createdDate: Timestamp.now(),
          paymentType: order.paymentType,
          transactionId: DateTime.now().millisecondsSinceEpoch.toString(),
          userId: ownerModel!.id.toString(),
          isCredit: true,
          type: Constant.owner,
          note: "Order Amount Credited".tr,
        ),
      );

      await FireStoreUtils.updateOwnerWallet(amount: ownerWalletTopAmount.toStringAsFixed(2), userId: ownerModel!.id.toString());

      if (order.adminCommissionVendor != null && order.adminCommissionVendor!.active == true) {
        // Admin Commission
        double vendorCommission = Constant.calculateAdminCommission(
          amount: (orderSubTotalAmount - discountAmount).toStringAsFixed(2),
          adminCommission: order.adminCommissionVendor,
        );
        await FireStoreUtils.setWalletTransaction(
          WalletTransactionModel(
            id: Constant.getUuid(),
            amount: vendorCommission.toString(),
            createdDate: Timestamp.now(),
            paymentType: order.paymentType,
            transactionId: order.transactionPaymentId,
            userId: ownerModel!.id.toString(),
            isCredit: false,
            type: Constant.owner,
            note: "Admin Commission Debited".tr,
          ),
        );
        await FireStoreUtils.updateOwnerWallet(amount: "-${vendorCommission.toString()}", userId: ownerModel!.id.toString());
      }

      if (order.paymentType == "Cash on Delivery") {
        // Driver tips
        if (order.deliveryTip != null && order.deliveryTip!.isNotEmpty && order.deliveryTip != '0.0' && order.deliveryTip != '0') {
          await FireStoreUtils.setWalletTransaction(
            WalletTransactionModel(
              id: Constant.getUuid(),
              amount: deliveryTip.toString(),
              createdDate: Timestamp.now(),
              paymentType: order.paymentType,
              transactionId: order.transactionPaymentId,
              userId: driverUserModel!.driverId.toString(),
              isCredit: true,
              type: Constant.driver,
              note: "Delivery Tip".tr,
            ),
          );
        }

        await FireStoreUtils.updateDriverWallet(amount: (deliveryTip).toString(), userId: driverUserModel!.driverId.toString());

        // Driver Commission Deduction
        if (order.adminCommissionDriver != null || order.adminCommissionDriver!.active == true) {
          double driverCommission = Constant.calculateAdminCommission(amount: order.deliveryCharge.toString(), adminCommission: order.adminCommissionDriver);

          await FireStoreUtils.setWalletTransaction(
            WalletTransactionModel(
              id: Constant.getUuid(),
              amount: driverCommission.toString(),
              createdDate: Timestamp.now(),
              paymentType: order.paymentType,
              transactionId: order.transactionPaymentId,
              userId: driverUserModel.driverId.toString(),
              isCredit: false,
              type: Constant.driver,
              note: "Admin Commission Debited".tr,
            ),
          );

          await FireStoreUtils.updateDriverWallet(amount: "-${driverCommission.toString()}", userId: driverUserModel.driverId.toString());
        }
        // Order Amount Deduction from Driver Wallet order is COD
        await FireStoreUtils.setWalletTransaction(
          WalletTransactionModel(
            id: Constant.getUuid(),
            amount: (ownerWalletTopAmount + platformFee).toStringAsFixed(2),
            createdDate: Timestamp.now(),
            paymentType: order.paymentType,
            transactionId: DateTime.now().millisecondsSinceEpoch.toString(),
            userId: driverUserModel.driverId.toString(),
            isCredit: false,
            type: Constant.driver,
            note: "Order Amount Debited".tr,
          ),
        );

        await FireStoreUtils.updateDriverWallet(amount: "-${(ownerWalletTopAmount + platformFee).toString()}", userId: driverUserModel.driverId.toString());
      } else {
        // Driver amount
        if (Constant.isDeliveryCharge == true && deliveryCharge > 0 && order.deliveryTaxList != null) {
          await FireStoreUtils.setWalletTransaction(
            WalletTransactionModel(
              id: Constant.getUuid(),
              amount: (deliveryCharge + deliveryTaxAmount).toString(),
              createdDate: Timestamp.now(),
              paymentType: order.paymentType,
              transactionId: order.transactionPaymentId,
              userId: driverUserModel!.driverId.toString(),
              isCredit: true,
              type: Constant.driver,
              note: "Delivery Charge".tr,
            ),
          );
        }

        await FireStoreUtils.updateDriverWallet(amount: (deliveryCharge + deliveryTaxAmount).toString(), userId: driverUserModel!.driverId.toString());

        // Driver tips
        if (order.deliveryTip != null && order.deliveryTip!.isNotEmpty && order.deliveryTip != '0.0' && order.deliveryTip != '0') {
          await FireStoreUtils.setWalletTransaction(
            WalletTransactionModel(
              id: Constant.getUuid(),
              amount: deliveryTip.toString(),
              createdDate: Timestamp.now(),
              paymentType: order.paymentType,
              transactionId: order.transactionPaymentId,
              userId: driverUserModel.driverId.toString(),
              isCredit: true,
              type: Constant.driver,
              note: "Delivery Tip".tr,
            ),
          );

          await FireStoreUtils.updateDriverWallet(amount: deliveryTip.toString(), userId: driverUserModel.driverId.toString());
        }

        // Driver Commission Deduction
        if (order.adminCommissionDriver != null || order.adminCommissionDriver!.active == true) {
          double driverCommission = Constant.calculateAdminCommission(amount: order.deliveryCharge.toString(), adminCommission: order.adminCommissionDriver);

          await FireStoreUtils.setWalletTransaction(
            WalletTransactionModel(
              id: Constant.getUuid(),
              amount: driverCommission.toString(),
              createdDate: Timestamp.now(),
              paymentType: order.paymentType,
              transactionId: order.transactionPaymentId,
              userId: driverUserModel.driverId.toString(),
              isCredit: false,
              type: Constant.driver,
              note: "Admin Commission Debited".tr,
            ),
          );

          await FireStoreUtils.updateDriverWallet(amount: "-${driverCommission.toString()}", userId: driverUserModel.driverId.toString());
        }
      }

      await FirebaseFirestore.instance.collection(CollectionName.orders).doc(order.id.toString()).update({"orderStatus": OrderStatus.orderComplete});
      await FirebaseFirestore.instance.collection(CollectionName.driver).doc(order.driverId).update({"status": "free", "activeOrderIds": []});
      getOrders();

      ShowToastDialog.successToast("Order completed successfully".tr);
    } catch (e) {
      log("Error completing order: $e");
      ShowToastDialog.errorToast("Failed to complete order".tr);
    }
  }

  Future<void> getNearestDrivers(double restaurantLat, double restaurantLng) async {
    try {
      availableDriverList.clear();

      QuerySnapshot driverSnapshot = await FirebaseFirestore.instance.collection(CollectionName.driver).where('isOnline', isEqualTo: true).where('status', isEqualTo: 'free').get();

      log("Driver count: ${driverSnapshot.docs.length}");

      if (driverSnapshot.docs.isEmpty) return;

      double radiusInKm = double.tryParse(Constant.driverRadius) ?? 25;
      bool isKm = Constant.driverDistanceType.toLowerCase() == "km";
      final double effectiveRadius = isKm ? radiusInKm : radiusInKm * 0.621371;

      List<Map<String, dynamic>> tempList = [];

      for (var doc in driverSnapshot.docs) {
        try {
          DriverUserModel driver = DriverUserModel.fromJson(doc.data() as Map<String, dynamic>);

          if (driver.location == null || driver.location!.latitude == null || driver.location!.longitude == null) continue;

          double distanceInMeters = Geolocator.distanceBetween(
            restaurantLat,
            restaurantLng,
            driver.location!.latitude!.toDouble(),
            driver.location!.longitude!.toDouble(),
          );

          double distance = isKm ? (distanceInMeters / 1000) : (distanceInMeters / 1609.34);

          if (distance <= effectiveRadius) {
            tempList.add({
              'driver': driver,
              'distance': distance,
            });
          }
        } catch (e) {
          log("Driver parse error => $e");
        }
      }

      tempList.sort((a, b) => a['distance'].compareTo(b['distance']));
      availableDriverList.assignAll(tempList.map((e) => e['driver'] as DriverUserModel).toList());

      log("FINAL UI DRIVER COUNT => ${availableDriverList.length}");
    } catch (e) {
      log("getNearestDrivers ERROR => $e");
    }
  }

  Future<void> assignDriverWithReplace(BuildContext context, OrderModel order) async {
    try {
      Navigator.pop(context);
      Constant.waitingLoader();
      String orderId = order.id!;
      String newDriverId = filteredSelectDriver.value.driverId!;
      String? oldDriverId = order.driverId;

      if (oldDriverId != null && oldDriverId.isNotEmpty && oldDriverId != newDriverId) {
        await FirebaseFirestore.instance.collection(CollectionName.driver).doc(oldDriverId).update({
          "status": "free",
          "activeOrderIds": [],
        });
      }

      await FirebaseFirestore.instance.collection(CollectionName.driver).doc(newDriverId).update({
        "status": "busy",
        "activeOrderIds": [orderId],
      });

      List<String> rejectedIds = List<String>.from(order.rejectedDriverIds ?? []);

      if (oldDriverId != null && oldDriverId.isNotEmpty && oldDriverId != newDriverId) {
        if (!rejectedIds.contains(oldDriverId)) {
          rejectedIds.add(oldDriverId);
        }
      }

      await FirebaseFirestore.instance.collection(CollectionName.orders).doc(orderId).update({
        "driverId": newDriverId,
        "orderStatus": OrderStatus.driverAssigned,
        "rejectedDriverIds": rejectedIds,
      });

      Get.back();
      getOrders();
      ShowToastDialog.successToast("Driver assigned successfully".tr);
    } catch (e) {
      log("Assign Driver Error => $e");
      Get.back();
      ShowToastDialog.errorToast("Something went wrong".tr);
    }
  }

  Future<void> computeAndSaveEtaLocalFallback(OrderModel order, {double avgKmph = 30.0}) async {
    try {
      if (order.id == null) return;

      // 1) PREP MINUTES = MAX item prep time
      int prepMinutes = 0;
      if (order.items != null && order.items!.isNotEmpty) {
        for (final item in order.items!) {
          final p = Constant.parsePreparationTime(item.preparationTime);
          if (p > prepMinutes) prepMinutes = p;
        }
      }
      if (prepMinutes == 0) prepMinutes = 10;

      // 2) VENDOR & CUSTOMER
      final vendorLoc = order.vendorAddress?.location;
      final customerLoc = order.customerAddress?.location;
      if (vendorLoc == null || vendorLoc.latitude == null || vendorLoc.longitude == null) {
        if (kDebugMode) {
          print('computeAndSaveEtaLocalFallback: vendor location missing, skipping ETA write for order ${order.id}');
        }
        return;
      }
      final vendorLat = vendorLoc.latitude!.toDouble();
      final vendorLng = vendorLoc.longitude!.toDouble();

      int vendorToCustomerMin = 0;
      if (customerLoc != null && customerLoc.latitude != null && customerLoc.longitude != null) {
        final km = Constant.haversineDistanceKm(
          vendorLat,
          vendorLng,
          customerLoc.latitude!.toDouble(),
          customerLoc.longitude!.toDouble(),
        );
        vendorToCustomerMin = Constant.estimateMinutesByDistanceKm(km, avgKmph: avgKmph);
      }

      // 3) DRIVER -> VENDOR (only if driver already assigned)
      int driverToVendorMin = 0;
      if (order.driverId != null && order.driverId!.isNotEmpty) {
        final drvDoc = await FirebaseFirestore.instance.collection(CollectionName.driver).doc(order.driverId).get();
        if (drvDoc.exists && drvDoc.data() != null) {
          final driver = DriverUserModel.fromJson(drvDoc.data()!);
          if (driver.location != null && driver.location!.latitude != null && driver.location!.longitude != null) {
            final km = Constant.haversineDistanceKm(
              driver.location!.latitude!.toDouble(),
              driver.location!.longitude!.toDouble(),
              vendorLat,
              vendorLng,
            );
            driverToVendorMin = Constant.estimateMinutesByDistanceKm(km, avgKmph: avgKmph);
          } else {
            if (kDebugMode) {
              print('computeAndSaveEtaLocalFallback: driver ${order.driverId} has no location yet');
            }
          }
        }
      }

      order.estimatedDeliveryTime ??= ETAModel();

      final total = prepMinutes + driverToVendorMin + vendorToCustomerMin;
      final estimatedAt = DateTime.now().add(Duration(minutes: total));

      order.estimatedDeliveryTime!
        ..prepMinutes = prepMinutes.toString()
        ..driverToVendorMinutes = driverToVendorMin.toString()
        ..vendorToCustomerMinutes = vendorToCustomerMin.toString()
        ..totalMinutes = total.toString()
        ..estimatedDeliveryAt = Timestamp.fromDate(estimatedAt)
        ..lastUpdated = Timestamp.now();

      FireStoreUtils.updateOrder(order);

      if (kDebugMode) {
        print('computeAndSaveEtaLocalFallback: wrote ETA for order ${order.id} -> '
            'prep=$prepMinutes, d2v=$driverToVendorMin, v2c=$vendorToCustomerMin, total=$total, eta=$estimatedAt');
      }
    } catch (e, st) {
      if (kDebugMode) {
        print('computeAndSaveEtaLocalFallback error: $e\n$st');
      }
    }
  }

  Future<void> addPaymentInWalletForRestaurant(OrderModel orderModel) async {
    OwnerModel? ownerModel;
    await FireStoreUtils.getRestaurantByRestaurantId(orderModel.vendorId.toString()).then(
      (value) async {
        if (value != null) {
          await FireStoreUtils.getOwnerByOwnerId(value.ownerId.toString()).then(
            (value) {
              if (value != null) {
                ownerModel = value;
              }
            },
          );
        }
      },
    );
    try {
      double orderSubTotalAmount = double.tryParse(orderModel.subTotal ?? "0") ?? 0;
      int discount = double.tryParse(orderModel.discount ?? "0")?.toInt() ?? 0;
      double tax = 0;

      tax = double.parse(Constant.calculateTax(amount: orderSubTotalAmount.toString(), taxModel: orderModel.taxList![0]).toString());

      double finalOwnerAmount = 0;
      double commissionBaseAmount = 0;

      if (orderModel.coupon != null && orderModel.coupon!.isVendorOffer == true) {
        finalOwnerAmount = orderSubTotalAmount + tax - discount;
        commissionBaseAmount = orderSubTotalAmount - discount;
      } else {
        finalOwnerAmount = orderSubTotalAmount + tax;
        commissionBaseAmount = orderSubTotalAmount;
      }

      /// --- ADMIN COMMISSION AMOUNT ---
      String commissionAmount = Constant.calculateAdminCommission(
        amount: commissionBaseAmount.toStringAsFixed(2),
        adminCommission: orderModel.adminCommissionVendor,
      ).toString();

      /// --- ADMIN COMMISSION TRANSACTION ---
      WalletTransactionModel adminCommissionTransaction = WalletTransactionModel(
        id: Constant.getUuid(),
        amount: commissionAmount,
        createdDate: Timestamp.now(),
        paymentType: orderModel.paymentType,
        transactionId: orderModel.transactionPaymentId,
        userId: ownerModel!.id.toString(),
        isCredit: false,
        type: Constant.owner,
        note: "Admin Commission",
      );

      /// --- COMMISSION DEDUCTION ---
      bool? debitSuccess = await FireStoreUtils.setWalletTransaction(adminCommissionTransaction);
      if (debitSuccess!) {
        await FireStoreUtils.updateOwnerWalletDebited(
          amount: commissionAmount,
          ownerID: ownerModel!.id.toString(),
        );
      }

      if (orderModel.paymentType != "Cash on Delivery") {
        WalletTransactionModel ownerTransaction = WalletTransactionModel(
          id: Constant.getUuid(),
          amount: finalOwnerAmount.toStringAsFixed(2),
          createdDate: Timestamp.now(),
          paymentType: orderModel.paymentType,
          transactionId: orderModel.transactionPaymentId,
          userId: ownerModel!.id.toString(),
          isCredit: true,
          type: Constant.owner,
          note: "Order Amount",
        );

        bool? creditSuccess = await FireStoreUtils.setWalletTransaction(ownerTransaction);
        if (creditSuccess!) {
          await FireStoreUtils.updateOwnerWallet(
            amount: finalOwnerAmount.toStringAsFixed(2),
            userId: ownerModel!.id.toString(),
          );
        }
      }
    } catch (e, stacktrace) {
      debugPrint("Error in addPaymentInWalletForRestaurant: $e");
      debugPrint("Stacktrace: $stacktrace");
    }
  }

  List<String> getNextValidStatuses({required String currentStatus, required String deliveryType}) {
    switch (currentStatus) {
      case OrderStatus.orderPending:
        return [
          OrderStatus.orderAccepted,
          OrderStatus.orderRejected,
          OrderStatus.orderCancel,
        ];

      case OrderStatus.orderAccepted:
        if (deliveryType == "take_away") {
          return [OrderStatus.orderOnReady];
        } else {
          return [];
        }

      case OrderStatus.driverAccepted:
        return [OrderStatus.orderOnReady];

      case OrderStatus.orderOnReady:
        if (deliveryType == "take_away") {
          return [OrderStatus.orderComplete];
        } else {
          return [];
        }

      case OrderStatus.driverPickup:
        return [OrderStatus.orderComplete];

      default:
        return [];
    }
  }

  Future<void> getSelfDeliveryDriversByOrder(OrderModel order) async {
    try {
      isLoading.value = true;
      selfDeliveryDriverList.clear();
      selectedSelfDeliveryDriver.value = DriverUserModel();
      VendorModel? vendor = await FireStoreUtils.getRestaurantByRestaurantId(order.vendorId.toString());
      if (vendor == null) {
        log("Vendor not found");
        return;
      }
      List<DriverUserModel>? drivers = await FireStoreUtils.getDriverByVendorId(vendor.id.toString());
      if (drivers != null && drivers.isNotEmpty) {
        selfDeliveryDriverList.assignAll(drivers);
        log("Self Drivers Count => ${drivers.length}");
      } else {
        log("No self drivers found");
      }
    } catch (e) {
      log("Error in getSelfDeliveryDriversByOrder => $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> selfDeliveryEtaLocalFallback(OrderModel order, {double avgKmph = 30.0}) async {
    try {
      if (order.id == null) return;

      // 1) PREP MINUTES = MAX item prep time
      int prepMinutes = 0;
      if (order.items != null && order.items!.isNotEmpty) {
        for (final item in order.items!) {
          final p = Constant.parsePreparationTime(item.preparationTime);
          if (p > prepMinutes) prepMinutes = p;
        }
      }
      if (prepMinutes == 0) prepMinutes = 10;

      // 2) VENDOR & CUSTOMER
      final vendorLoc = order.vendorAddress?.location;
      final customerLoc = order.customerAddress?.location;
      if (vendorLoc == null || vendorLoc.latitude == null || vendorLoc.longitude == null) {
        if (kDebugMode) {
          print('computeAndSaveEtaLocalFallback: vendor location missing, skipping ETA write for order ${order.id}');
        }
        return;
      }
      final vendorLat = vendorLoc.latitude!.toDouble();
      final vendorLng = vendorLoc.longitude!.toDouble();

      int vendorToCustomerMin = 0;
      if (customerLoc != null && customerLoc.latitude != null && customerLoc.longitude != null) {
        final km = Constant.haversineDistanceKm(
          vendorLat,
          vendorLng,
          customerLoc.latitude!.toDouble(),
          customerLoc.longitude!.toDouble(),
        );
        vendorToCustomerMin = Constant.estimateMinutesByDistanceKm(km, avgKmph: avgKmph);
      }

      // 3) DRIVER -> VENDOR (only if driver already assigned)
      int driverToVendorMin = 0;
      if (order.driverId != null && order.driverId!.isNotEmpty) {
        final drvDoc = await FirebaseFirestore.instance.collection(CollectionName.driver).doc(order.driverId).get();
        if (drvDoc.exists && drvDoc.data() != null) {
          final driver = DriverUserModel.fromJson(drvDoc.data()!);
          if (driver.location != null && driver.location!.latitude != null && driver.location!.longitude != null) {
            final km = Constant.haversineDistanceKm(
              driver.location!.latitude!.toDouble(),
              driver.location!.longitude!.toDouble(),
              vendorLat,
              vendorLng,
            );
            driverToVendorMin = Constant.estimateMinutesByDistanceKm(km, avgKmph: avgKmph);
          } else {
            if (kDebugMode) {
              print('computeAndSaveEtaLocalFallback: driver ${order.driverId} has no location yet');
            }
          }
        }
      }

      order.estimatedDeliveryTime ??= ETAModel();

      final total = prepMinutes + driverToVendorMin + vendorToCustomerMin;
      final estimatedAt = DateTime.now().add(Duration(minutes: total));

      order.estimatedDeliveryTime!
        ..prepMinutes = prepMinutes.toString()
        ..driverToVendorMinutes = driverToVendorMin.toString()
        ..vendorToCustomerMinutes = vendorToCustomerMin.toString()
        ..totalMinutes = total.toString()
        ..estimatedDeliveryAt = Timestamp.fromDate(estimatedAt)
        ..lastUpdated = Timestamp.now();

      FireStoreUtils.updateOrder(order);

      if (kDebugMode) {
        print('computeAndSaveEtaLocalFallback: wrote ETA for order ${order.id} -> '
            'prep=$prepMinutes, d2v=$driverToVendorMin, v2c=$vendorToCustomerMin, total=$total, eta=$estimatedAt');
      }
    } catch (e, st) {
      if (kDebugMode) {
        print('computeAndSaveEtaLocalFallback error: $e\n$st');
      }
    }
  }

}

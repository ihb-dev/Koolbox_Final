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
    // Order deletion bypasses lifecycle, refund, and driver-assignment cleanup.
    // Keep the record and direct administrators to the authorized order flow.
    ShowToastDialog.errorToast("Order records cannot be deleted directly. Resolve the order through its status workflow or contact support.".tr);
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
    ShowToastDialog.errorToast(
      "Order completion is confirmed through the customer and driver lifecycle.".tr,
    );
  }

  Future<void> getNearestDrivers(double restaurantLat, double restaurantLng) async {
    try {
      availableDriverList.clear();

      QuerySnapshot driverSnapshot = await FirebaseFirestore.instance
          .collection(CollectionName.driver)
          .where('isOnline', isEqualTo: true)
          .where('active', isEqualTo: true)
          .where('isVerified', isEqualTo: true)
          .where('status', isEqualTo: 'free')
          .get();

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
    Navigator.pop(context);
    Constant.waitingLoader();
    try {
      final orderId = order.id?.trim() ?? '';
      final newDriverId = filteredSelectDriver.value.driverId?.trim() ?? '';
      final oldDriverId = order.driverId?.trim() ?? '';
      if (orderId.isEmpty || newDriverId.isEmpty) {
        throw StateError('Order and driver IDs are required for assignment.');
      }
      if (oldDriverId.isNotEmpty && oldDriverId != newDriverId) {
        ShowToastDialog.errorToast(
          "An assigned driver cannot be replaced through this action.".tr,
        );
        return;
      }

      // The callable validates the operator claim and driver eligibility, then
      // updates the order plus activeOrderIds/status atomically on the server.
      if (!await FireStoreUtils.assignOrderDriver(
        orderId: orderId,
        driverId: newDriverId,
      )) {
        ShowToastDialog.errorToast(
          "Driver assignment failed. Check operator access and refresh the order.".tr,
        );
        return;
      }

      getOrders();
      ShowToastDialog.successToast("Driver assigned successfully".tr);
    } catch (e) {
      log("Assign Driver Error => $e");
      ShowToastDialog.errorToast("Something went wrong".tr);
    } finally {
      Get.back();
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

      // ETA is display-only; order documents are server-managed.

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
    // Wallet settlement is server-owned. Do not create ledger entries or
    // mutate balances from the Admin client.
    ShowToastDialog.errorToast(
      "Wallet settlement is handled by the server.".tr,
    );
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
          return [OrderStatus.driverAssigned];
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
      List<DriverUserModel>? drivers = await FireStoreUtils.getAvailableSelfDeliveryDriversByVendorId(vendor.id.toString());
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

      // ETA is display-only; order documents are server-managed.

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

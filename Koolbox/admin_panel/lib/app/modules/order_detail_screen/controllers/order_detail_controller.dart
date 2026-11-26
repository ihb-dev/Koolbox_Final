import 'dart:developer';

import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/order_status.dart';
import 'package:admin_panel/app/models/order_model.dart';
import 'package:admin_panel/app/models/driver_user_model.dart';
import 'package:admin_panel/app/models/user_model.dart';
import 'package:admin_panel/app/models/vendor_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderDetailController extends GetxController {
  RxString title = "Order Detail".tr.obs;
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();
  RxBool isLoading = true.obs;
  Rx<OrderModel> bookingModel = OrderModel().obs;
  Rx<DriverUserModel> driverModel = DriverUserModel().obs;
  Rx<UserModel> userModel = UserModel().obs;

  /// Vendor / restaurant for this order. Loaded in parallel with the
  /// customer/driver fetches so the page renders without N+1 lookups.
  Rx<VendorModel> vendorModel = VendorModel().obs;

  @override
  void onInit() {
    getArgument();
    super.onInit();
  }

  Future<void> getArgument() async {
    isLoading.value = true;
    final String orderId = Get.parameters['orderId']!;

    try {
      // Currency model is required by `Constant.amountShow` and
      // `Constant.calculateFinalAmount` — both force-unwrap
      // `Constant.currencyModel`. If the admin lands here directly
      // (not via the dashboard) it may not be loaded yet, which
      // surfaces as "Error calculating final amount: Unexpected null
      // value." in the console and blank prices on the page.
      if (Constant.currencyModel == null) {
        await Constant.getCurrencyData();
      }

      final order = await FireStoreUtils.getOrderByOrderId(orderId);
      if (order != null) {
        bookingModel.value = order;
      }
      _computeTaxBreakdown();

      // Fetch customer / driver / vendor in parallel — they're
      // independent reads and the page is meaningless until each is
      // ready (or known-missing).
      await Future.wait([
        _loadCustomer(),
        _loadDriver(),
        _loadVendor(),
      ]);
    } catch (e) {
      log('OrderDetailController.getArgument error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadCustomer() async {
    final id = bookingModel.value.customerId;
    if (id == null || id.isEmpty) return;
    final value = await FireStoreUtils.getCustomerByCustomerID(id);
    if (value != null) userModel.value = value;
  }

  Future<void> _loadDriver() async {
    final id = bookingModel.value.driverId;
    if (id == null || id.isEmpty) return;
    final value = await FireStoreUtils.getDriverByDriverID(id);
    if (value != null) driverModel.value = value;
  }

  Future<void> _loadVendor() async {
    final id = bookingModel.value.vendorId;
    if (id == null || id.isEmpty) return;
    final value = await FireStoreUtils.getRestaurantByRestaurantId(id);
    if (value != null) vendorModel.value = value;
  }

  RxDouble restaurantTaxAmount = 0.0.obs;
  RxDouble packagingTaxAmount = 0.0.obs;
  RxDouble deliveryTaxAmount = 0.0.obs;

  /// Public alias kept so existing call sites keep compiling.
  double getTotalTax() => _computeTaxBreakdown();

  /// Recomputes the per-bucket tax amounts from the order's tax lists.
  /// Idempotent — safe to call multiple times.
  double _computeTaxBreakdown() {
    restaurantTaxAmount.value = 0.0;
    packagingTaxAmount.value = 0.0;
    deliveryTaxAmount.value = 0.0;

    // Restaurant (item-level) tax.
    for (var element in (bookingModel.value.taxList ?? [])) {
      restaurantTaxAmount.value += Constant.calculateTax(
        amount: ((double.parse(bookingModel.value.subTotal ?? '0.0')) -
                double.parse((bookingModel.value.discount ?? '0.0').toString()))
            .toString(),
        taxModel: element,
      );
    }

    // Delivery tax (skip if delivery-charge is disabled or zero).
    if (Constant.isDeliveryCharge == true &&
        bookingModel.value.deliveryCharge != "0.0" &&
        bookingModel.value.deliveryCharge != "0") {
      for (var element in (bookingModel.value.deliveryTaxList ?? [])) {
        deliveryTaxAmount.value += Constant.calculateTax(
          amount: bookingModel.value.deliveryCharge.toString(),
          taxModel: element,
        );
      }
    }

    // Packaging tax.
    for (var element in (bookingModel.value.packagingTaxList ?? [])) {
      packagingTaxAmount.value += Constant.calculateTax(
        amount: bookingModel.value.packagingFee.toString(),
        taxModel: element,
      );
    }
    return restaurantTaxAmount.value +
        packagingTaxAmount.value +
        deliveryTaxAmount.value;
  }

  // ──────────────────────────── Display helpers ────────────────────────

  /// Total quantity of all items in the order (sum of `quantity`).
  int get totalItemsQty {
    final items = bookingModel.value.items ?? [];
    return items.fold<int>(0, (sum, c) => sum + (c.quantity ?? 0));
  }

  /// Total number of distinct line items.
  int get distinctItemsCount => bookingModel.value.items?.length ?? 0;

  /// Final amount as computed by Constant.calculateFinalAmount — wraps
  /// the (slightly heavy) calculation so the view doesn't have to
  /// remember to call it.
  double get finalAmount => Constant.calculateFinalAmount(bookingModel.value);

  /// Pretty payment-type label, falls back to the raw value or "—".
  String get paymentTypeLabel {
    final raw = bookingModel.value.paymentType;
    if (raw == null || raw.isEmpty) return "—";
    return raw;
  }

  /// True when the order is in a terminal cancelled / rejected state.
  bool get isCancelled {
    final s = bookingModel.value.orderStatus;
    return s == OrderStatus.orderCancel || s == OrderStatus.orderRejected;
  }

  /// True when the order has reached the completion state.
  bool get isCompleted =>
      bookingModel.value.orderStatus == OrderStatus.orderComplete;
}

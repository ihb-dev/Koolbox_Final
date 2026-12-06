// ignore_for_file: depend_on_referenced_packages

import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:customer/app/models/add_address_model.dart';
import 'package:customer/app/models/admin_commission.dart';
import 'package:customer/app/models/cart_model.dart';
import 'package:customer/app/models/coupon_model.dart';
import 'package:customer/app/models/tax_model.dart';

class OrderModel {
  String? id;
  String? customerId;
  String? vendorId;
  String? driverId;
  String? orderStatus;
  String? customerStatus;
  String? internalStatus;
  List<CartModel>? items;
  AddAddressModel? customerAddress;
  AddAddressModel? vendorAddress;
  String? paymentType;
  bool? paymentStatus;
  String? paymentState;
  bool? customerReceiptConfirmed;
  bool? driverDeliveryReported;
  String? discount;
  String? transactionPaymentId;
  String? totalAmount;
  String? subTotal;
  String? deliveryInstruction;
  String? cookingInstruction;
  AdminCommission? adminCommissionDriver;
  AdminCommission? adminCommissionVendor;
  Timestamp? createdAt;
  CouponModel? coupon;
  List<TaxModel>? taxList;
  List<TaxModel>? packagingTaxList;
  List<TaxModel>? deliveryTaxList;
  // Snapshot of the global tax mode at the moment this order was placed
  // ("order_wise" or "product_wise"). Audit-only; downstream display still
  // works from taxList regardless of mode. Null for orders created before
  // this field was introduced — treat as "order_wise" (legacy behavior).
  String? taxMode;
  bool? foodIsReadyToPickup;
  List<dynamic>? rejectedDriverIds;
  String? cancelledBy;
  String? deliveryCharge;
  String? cancelledReason;
  Timestamp? assignedAt;
  String? deliveryType;
  String? platFormFee;
  String? packagingFee;
  String? deliveryTip;
  ETAModel? estimatedDeliveryTime;
  String? zoneId;
  // Batching (Phase 1). Null/empty when order is solo.
  String? batchId;
  int? batchSequence;
  Timestamp? pickupCompletedAt;

  OrderModel(
      {this.id,
      this.customerId,
      this.vendorId,
      this.driverId,
      this.orderStatus,
      this.customerStatus,
      this.internalStatus,
      this.items,
      this.customerAddress,
      this.vendorAddress,
      this.createdAt,
      this.paymentType,
      this.paymentStatus,
      this.paymentState,
      this.customerReceiptConfirmed,
      this.driverDeliveryReported,
      this.discount,
      this.transactionPaymentId,
      this.coupon,
      this.totalAmount,
      this.subTotal,
      this.deliveryInstruction,
      this.cookingInstruction,
      this.adminCommissionVendor,
      this.adminCommissionDriver,
      this.taxList,
      this.packagingTaxList,
      this.deliveryTaxList,
      this.foodIsReadyToPickup,
      this.rejectedDriverIds,
      this.cancelledBy,
      this.deliveryCharge,
      this.cancelledReason,
      this.assignedAt,
      this.platFormFee,
      this.packagingFee,
      this.deliveryTip,
      this.deliveryType,
      this.estimatedDeliveryTime,
      this.zoneId});

  @override
  String toString() {
    return 'OrderModel{id: $id, customerId: $customerId, platFormFee: $platFormFee,packagingTaxList: $packagingTaxList,deliveryTaxList: $deliveryTaxList,packagingFee: $packagingFee,deliveryTip: $deliveryTip, vendorId: $vendorId, driverId: $driverId, orderStatus: $orderStatus, items: $items, customerAddress: $customerAddress, vendorAddress: $vendorAddress, paymentType: $paymentType, paymentStatus: $paymentStatus, discount: $discount, totalAmount: $totalAmount, subTotal: $subTotal, deliveryInstruction: $deliveryInstruction, cookingInstruction: $cookingInstruction, adminCommissionDriver: $adminCommissionDriver, createdAt: $createdAt, coupon: $coupon, taxList: $taxList, requestDriverID: $rejectedDriverIds, cancelledBy: $cancelledBy, cancelledReason: $cancelledReason, assignedAt: $assignedAt , deliveryType:$deliveryType, estimatedDeliveryTime: $estimatedDeliveryTime}';
  }

  OrderModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    customerId = json['customerId'];
    vendorId = json['vendorId'];
    driverId = json['driverId'];
    final rawOrderStatus = json['orderStatus']?.toString();
    customerStatus = json['customerStatus']?.toString() ??
        _customerStatusFromLegacy(rawOrderStatus);
    internalStatus = json['internalStatus']?.toString();
    orderStatus = _legacyStatusFromCustomer(customerStatus) ?? rawOrderStatus;
    createdAt = json['createdAt'];
    paymentType = json['paymentType'];
    paymentState = json['paymentState']?.toString() ??
        (json['paymentStatus'] == true || json['paymentStatus'] == 'paid'
            ? 'paid'
            : 'unpaid');
    paymentStatus = json['paymentStatus'] == true ||
        json['paymentStatus'] == 'paid' ||
        paymentState == 'paid';
    customerReceiptConfirmed = json['customerReceiptConfirmed'] == true;
    driverDeliveryReported = json['driverDeliveryReported'] == true;
    discount = json['discount'];
    transactionPaymentId = json['transactionPaymentId'];
    totalAmount = json['totalAmount'];
    subTotal = json['subTotal'];
    deliveryInstruction = json['deliveryInstruction'];
    cookingInstruction = json['cookingInstruction'];
    if (json['cartItems'] != null) {
      if (json['cartItems'] is List) {
        items = List<CartModel>.from(
            json['cartItems'].map((x) => CartModel.fromJson(x)));
      } else {
        items = [];
      }
    } else {
      items = [];
    }
    customerAddress = json['customerAddress'] != null
        ? AddAddressModel.fromJson(json['customerAddress'])
        : AddAddressModel();
    vendorAddress = json['vendorAddress'] != null
        ? AddAddressModel.fromJson(json['vendorAddress'])
        : AddAddressModel();
    adminCommissionDriver = json['admin_commission_driver'] != null
        ? AdminCommission.fromJson(json['admin_commission_driver'])
        : null;

    adminCommissionVendor = json['admin_commission_vendor'] != null
        ? AdminCommission.fromJson(json['admin_commission_vendor'])
        : null;
    coupon =
        json['coupon'] != null ? CouponModel.fromJson(json['coupon']) : null;
    if (json['taxList'] != null) {
      taxList = <TaxModel>[];
      json['taxList'].forEach((v) {
        taxList!.add(TaxModel.fromJson(v));
      });
    }
    if (json['packagingTaxList'] != null) {
      packagingTaxList = <TaxModel>[];
      json['packagingTaxList'].forEach((v) {
        packagingTaxList!.add(TaxModel.fromJson(v));
      });
    }
    if (json['deliveryTaxList'] != null) {
      deliveryTaxList = <TaxModel>[];
      json['deliveryTaxList'].forEach((v) {
        deliveryTaxList!.add(TaxModel.fromJson(v));
      });
    }
    taxMode = json['taxMode'];
    foodIsReadyToPickup = json['foodIsReadyToPickup'] ?? json['foodReady'];
    rejectedDriverIds = json['rejectedDriverIds'] ?? [];
    cancelledBy = json['cancelledBy'];
    deliveryCharge = json['deliveryCharge'];
    cancelledReason = json['cancelledReason'];
    assignedAt = json['assignedAt'] ?? json['driverAssignedAt'];
    deliveryType = json['deliveryType'];
    platFormFee = json['platFormFee'];
    packagingFee = json['packagingFee'];
    deliveryTip = json['deliveryTip'];
    batchId = json['batchId'];
    batchSequence = json['batchSequence'] is int
        ? json['batchSequence']
        : int.tryParse(json['batchSequence']?.toString() ?? '');
    pickupCompletedAt = json['pickupCompletedAt'];
    zoneId = json['zoneId'];
    estimatedDeliveryTime = json['estimatedDeliveryTime'] != null
        ? ETAModel.fromJson(json['estimatedDeliveryTime'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['customerId'] = customerId;
    data['vendorId'] = vendorId;
    data['driverId'] = driverId;
    data['orderStatus'] = orderStatus;
    data['customerStatus'] = customerStatus;
    data['internalStatus'] = internalStatus;
    data['createdAt'] = createdAt;
    data['paymentType'] = paymentType;
    data['paymentStatus'] = paymentStatus;
    data['paymentState'] = paymentState;
    data['customerReceiptConfirmed'] = customerReceiptConfirmed;
    data['driverDeliveryReported'] = driverDeliveryReported;
    data['discount'] = discount;
    data['transactionPaymentId'] = transactionPaymentId;
    data['totalAmount'] = totalAmount;
    data['subTotal'] = subTotal;
    data['deliveryInstruction'] = deliveryInstruction;
    data['cookingInstruction'] = cookingInstruction;
    if (items != null) {
      data['cartItems'] = items!.map((item) => item.toJson()).toList();
    }
    if (customerAddress != null) {
      data['customerAddress'] = customerAddress!.toJson();
    }
    if (vendorAddress != null) {
      data['vendorAddress'] = vendorAddress!.toJson();
    }
    if (adminCommissionDriver != null) {
      data['admin_commission_driver'] = adminCommissionDriver!.toJson();
    }
    if (adminCommissionVendor != null) {
      data['admin_commission_vendor'] = adminCommissionVendor!.toJson();
    }
    if (coupon != null) {
      data['coupon'] = coupon!.toJson();
    }
    if (taxList != null) {
      data['taxList'] = taxList!.map((v) => v.toJson()).toList();
    }
    if (packagingTaxList != null) {
      data['packagingTaxList'] =
          packagingTaxList!.map((v) => v.toJson()).toList();
    }
    if (deliveryTaxList != null) {
      data['deliveryTaxList'] =
          deliveryTaxList!.map((v) => v.toJson()).toList();
    }
    if (taxMode != null) {
      data['taxMode'] = taxMode;
    }
    data['rejectedDriverIds'] = rejectedDriverIds;
    data['foodIsReadyToPickup'] = foodIsReadyToPickup;
    data['cancelledBy'] = cancelledBy;
    data['deliveryCharge'] = deliveryCharge;
    data['cancelledReason'] = cancelledReason;
    data['assignedAt'] = assignedAt;
    data['deliveryType'] = deliveryType;
    data['platFormFee'] = platFormFee;
    data['packagingFee'] = packagingFee;
    data['deliveryTip'] = deliveryTip;
    data['batchId'] = batchId;
    data['batchSequence'] = batchSequence;
    data['pickupCompletedAt'] = pickupCompletedAt;
    data['zoneId'] = zoneId;
    if (estimatedDeliveryTime != null) {
      data['estimatedDeliveryTime'] = estimatedDeliveryTime!.toJson();
    }
    return data;
  }

  static String? _customerStatusFromLegacy(String? status) {
    switch (status) {
      case 'order_pending':
        return 'pending';
      case 'order_accepted':
      case 'order_on_ready':
      case 'driver_assigned':
      case 'driver_accepted':
        return 'preparing';
      case 'driver_picked':
        return 'on_the_way';
      case 'order_complete':
        return 'completed';
      case 'order_cancel':
      case 'order_rejected':
        return 'cancelled';
      default:
        return null;
    }
  }

  static String? _legacyStatusFromCustomer(String? status) {
    switch (status) {
      case 'pending':
        return 'order_pending';
      case 'preparing':
        return 'order_accepted';
      case 'on_the_way':
        return 'driver_picked';
      case 'completed':
        return 'order_complete';
      case 'cancelled':
        return 'order_cancel';
      default:
        return null;
    }
  }
}

class ETAModel {
  String? prepMinutes;
  String? driverToVendorMinutes;
  String? vendorToCustomerMinutes;
  String? totalMinutes;
  Timestamp? estimatedDeliveryAt;
  Timestamp? lastUpdated;

  ETAModel(
      {this.prepMinutes,
      this.driverToVendorMinutes,
      this.vendorToCustomerMinutes,
      this.totalMinutes,
      this.estimatedDeliveryAt,
      this.lastUpdated});

  ETAModel.fromJson(Map<String, dynamic> json) {
    prepMinutes = json['prepMinutes'];
    driverToVendorMinutes = json['driverToVendorMinutes'];
    vendorToCustomerMinutes = json['vendorToCustomerMinutes'];
    totalMinutes = json['totalMinutes'];
    estimatedDeliveryAt = json['estimatedDeliveryAt'];
    lastUpdated = json['lastUpdated'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['prepMinutes'] = prepMinutes;
    data['driverToVendorMinutes'] = driverToVendorMinutes;
    data['vendorToCustomerMinutes'] = vendorToCustomerMinutes;
    data['totalMinutes'] = totalMinutes;
    data['estimatedDeliveryAt'] = estimatedDeliveryAt;
    data['lastUpdated'] = lastUpdated;
    return data;
  }
}

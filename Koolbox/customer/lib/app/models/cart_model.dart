import 'dart:convert';

import 'package:customer/app/models/tax_model.dart';
import 'package:customer/app/models/variation_model.dart';

class CartModel {
  int? id;
  String? productId;
  String? customerId;
  int? quantity;
  double? itemPrice;
  double? totalAmount;
  String? productName;
  List<dynamic>? addOns;
  VariationModel? variation;
  String? vendorId;
  String? preparationTime;
  List<TaxModel>? taxes;

  CartModel({
    this.id,
    this.productId,
    this.customerId,
    this.quantity,
    this.itemPrice,
    this.totalAmount,
    this.productName,
    this.addOns,
    this.variation,
    this.vendorId,
    this.preparationTime,
    this.taxes,
  });

  @override
  String toString() {
    return 'CartModel{id: $id, productId: $productId, customerId: $customerId, quantity: $quantity, itemPrice: $itemPrice, totalAmount: $totalAmount, productName: $productName, addOns: $addOns, variation: $variation, vendorId: $vendorId, preparationTime: $preparationTime}';
  }

  CartModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    productId = json['productId'];
    customerId = json['customerId'];
    quantity = json['quantity'];
    itemPrice = double.tryParse(json['itemPrice'].toString()) ?? 0.0;
    totalAmount = double.tryParse(json['totalAmount'].toString()) ?? 0.0;
    productName = json['productName'];
    addOns = json['addOns'] == "null" || json['addOns'] == null
        ? null
        : "String" == json['addOns'].runtimeType.toString()
            ? List<dynamic>.from(jsonDecode(json['addOns']))
            : List<dynamic>.from(json['addOns']);
    variation = json['variation'] == "null" || json['variation'] == null
        ? null
        : "String" == json['variation'].runtimeType.toString()
            ? VariationModel.fromJson(jsonDecode(json['variation']))
            : VariationModel.fromJson(json['variation']);
    vendorId = json['vendorId'];
    preparationTime = json['preparationTime'];
    // Taxes may arrive as a JSON-encoded string (SQLite) or a List (fresh).
    final rawTaxes = json['taxes'];
    if (rawTaxes == null || rawTaxes == 'null') {
      taxes = null;
    } else if (rawTaxes is String) {
      if (rawTaxes.isEmpty || rawTaxes == '[]') {
        taxes = null;
      } else {
        final decoded = jsonDecode(rawTaxes) as List<dynamic>;
        taxes = decoded
            .map((v) => TaxModel.fromJson(Map<String, dynamic>.from(v as Map)))
            .toList();
      }
    } else if (rawTaxes is List) {
      taxes = rawTaxes
          .map((v) => TaxModel.fromJson(Map<String, dynamic>.from(v as Map)))
          .toList();
    } else {
      taxes = null;
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['productId'] = productId;
    data['customerId'] = customerId;
    data['quantity'] = quantity;
    data['itemPrice'] = itemPrice;
    data['totalAmount'] = totalAmount;
    data['productName'] = productName;
    data['addOns'] = addOns;
    if (variation != null) {
      data['variation'] = variation!.toJson();
    }
    data['vendorId'] = vendorId;
    data['preparationTime'] = preparationTime;
    if (taxes != null) {
      data['taxes'] = taxes!.map((t) => t.toJson()).toList();
    }
    return data;
  }

  CartModel copyWith({
    int? id,
    String? productId,
    String? customerId,
    int? quantity,
    double? itemPrice,
    double? totalAmount,
    String? productName,
    List<dynamic>? addOns,
    VariationModel? variation,
    String? vendorId,
    String? preparationTime,
    List<TaxModel>? taxes,
  }) {
    return CartModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      customerId: customerId ?? this.customerId,
      quantity: quantity ?? this.quantity,
      itemPrice: itemPrice ?? this.itemPrice,
      totalAmount: totalAmount ?? this.totalAmount,
      productName: productName ?? this.productName,
      addOns: addOns ?? this.addOns,
      variation: variation ?? this.variation,
      vendorId: vendorId ?? this.vendorId,
      preparationTime: preparationTime ?? this.preparationTime,
      taxes: taxes ?? this.taxes,
    );
  }
}

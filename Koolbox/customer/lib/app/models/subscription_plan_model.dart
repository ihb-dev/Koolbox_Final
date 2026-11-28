// ignore_for_file: depend_on_referenced_packages

import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;

class SubscriptionPlanModel {
  String? id;
  String? title;
  String? description;
  String? image;
  String? price;
  String? expireDays;
  String? totalProducts;
  String? totalOrders;
  bool? isSelfDelivery;
  bool? isAdminCommissionDeduct;
  bool? status;
  String? type;
  Timestamp? createdAt;

  SubscriptionPlanModel(
      {this.id,
      this.title,
      this.description,
      this.image,
      this.price,
      this.expireDays,
      this.totalProducts,
      this.totalOrders,
      this.isSelfDelivery,
      this.isAdminCommissionDeduct,
      this.status,
      this.type,
      this.createdAt});

  SubscriptionPlanModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    description = json['description'];
    image = json['image'];
    price = json['price'];
    expireDays = json['expireDays'];
    totalProducts = json['totalProducts'];
    totalOrders = json['totalOrders'];
    isSelfDelivery = json['isSelfDelivery'];
    isAdminCommissionDeduct = json['isAdminCommissionDeduct'];
    status = json['status'];
    type = json['type'];
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['description'] = description;
    data['image'] = image;
    data['price'] = price;
    data['expireDays'] = expireDays;
    data['totalProducts'] = totalProducts;
    data['totalOrders'] = totalOrders;
    data['isSelfDelivery'] = isSelfDelivery ?? false;
    data['isAdminCommissionDeduct'] = isAdminCommissionDeduct ?? false;
    data['status'] = status ?? true;
    data['type'] = type;
    data['createdAt'] = createdAt;
    return data;
  }
}

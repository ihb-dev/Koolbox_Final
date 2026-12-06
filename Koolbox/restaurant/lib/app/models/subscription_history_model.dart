import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:restaurant/app/models/subscription_plan_model.dart';

class SubscriptionHistoryModel {
  String? id;
  String? ownerId;
  String? vendorId;
  SubscriptionPlanModel? subscriptionPlan;
  String? paymentType;
  Timestamp? expireDate;
  Timestamp? createdAt;

  SubscriptionHistoryModel(
      {this.id,
      this.ownerId,
      this.vendorId,
      this.subscriptionPlan,
      this.paymentType,
      this.expireDate,
      this.createdAt});

  SubscriptionHistoryModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    ownerId = json['ownerId'];
    vendorId = json['vendorId'];
    subscriptionPlan = json['subscriptionPlan'] != null
        ? SubscriptionPlanModel.fromJson(json['subscriptionPlan'])
        : SubscriptionPlanModel();
    paymentType = json['paymentType'];
    expireDate = json['expireDate'];
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['ownerId'] = ownerId;
    data['vendorId'] = vendorId;
    if (subscriptionPlan != null) {
      data['subscriptionPlan'] = subscriptionPlan!.toJson();
    }
    data['paymentType'] = paymentType;
    data['expireDate'] = expireDate;
    data['createdAt'] = createdAt;
    return data;
  }
}

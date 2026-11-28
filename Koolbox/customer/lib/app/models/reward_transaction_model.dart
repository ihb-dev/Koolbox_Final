import 'package:cloud_firestore/cloud_firestore.dart';

class RewardTransactionModel {
  static const String typeEarned = 'earned';
  static const String typeRedeemed = 'redeemed';
  static const String typeExpired = 'expired';

  String? id;
  String? userId;
  String? type;
  int? points;
  String? orderId;
  String? note;
  Timestamp? createdAt;

  RewardTransactionModel({
    this.id,
    this.userId,
    this.type,
    this.points,
    this.orderId,
    this.note,
    this.createdAt,
  });

  RewardTransactionModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['userId'];
    type = json['type'];
    points = (json['points'] is int)
        ? json['points']
        : int.tryParse(json['points']?.toString() ?? '0') ?? 0;
    orderId = json['orderId'];
    note = json['note'];
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['userId'] = userId;
    data['type'] = type;
    data['points'] = points;
    data['orderId'] = orderId;
    data['note'] = note;
    data['createdAt'] = createdAt;
    return data;
  }

  bool get isCredit => type == typeEarned;
}

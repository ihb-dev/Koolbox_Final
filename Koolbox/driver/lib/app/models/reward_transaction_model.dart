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
}

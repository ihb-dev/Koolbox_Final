// ignore_for_file: depend_on_referenced_packages

import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;

class NotificationModel {
  String? id;
  String? type;
  String? userType;
  String? title;
  String? description;
  String? orderId;
  String? ownerId;
  String? customerId;
  String? driverId;
  String? employeeId;
  String? senderId;
  bool? isRead;
  Timestamp? createdAt;

  NotificationModel({
    this.id,
    this.title,
    this.description,
    this.orderId,
    this.ownerId,
    this.customerId,
    this.driverId,
    this.senderId,
    this.employeeId,
    this.createdAt,
    this.isRead,
    this.userType,
    this.type,
  });

  NotificationModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    type = json['type'];
    description = json['description'];
    orderId = json['orderId'];
    ownerId = json['ownerId'];
    customerId = json['customerId'];
    driverId = json['driverId'];
    senderId = json['senderId'];
    employeeId = json['employeeId'];
    createdAt = json['createdAt'];
    isRead = json['isRead'];
    userType = json['userType'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['type'] = type;
    data['description'] = description;
    data['orderId'] = orderId;
    data['customerId'] = customerId;
    data['driverId'] = driverId;
    data['ownerId'] = ownerId;
    data['senderId'] = senderId;
    data['employeeId'] = employeeId;
    data['createdAt'] = createdAt;
    data['isRead'] = isRead;
    data['userType'] = userType;
    return data;
  }

  Map<String, dynamic> toNotificationJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['type'] = type;
    data['description'] = description;
    data['orderId'] = orderId;
    data['customerId'] = customerId;
    data['ownerId'] = ownerId;
    data['driverId'] = driverId;
    data['employeeId'] = employeeId;
    data['senderId'] = senderId;
    data['isRead'] = isRead;
    data['userType'] = userType;
    return data;
  }
}

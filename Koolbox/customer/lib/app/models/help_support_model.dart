// ignore_for_file: depend_on_referenced_packages

import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;

class HelpSupportModel {
  String? id;
  String? orderId;
  String? issue;
  String? status;
  String? employeeId;
  String? userId;
  Timestamp? openAt;
  Timestamp? closeAt;
  List<String>? photo;
  String? type;

  HelpSupportModel({
    this.id,
    this.orderId,
    this.issue,
    this.status,
    this.openAt,
    this.closeAt,
    this.type,
    this.photo,
    this.employeeId,
    this.userId,
  });

  HelpSupportModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    orderId = json['orderId'];
    issue = json['issue'];
    status = json['status'];
    employeeId = json['employeeId'];
    userId = json['userId'];
    openAt = json['openAt'];
    closeAt = json['closeAt'];
    photo = (json['photo'] as List?)?.map((e) => e.toString()).toList() ?? [];
    type = json['type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['orderId'] = orderId;
    data['issue'] = issue;
    data['status'] = status;
    data['employeeId'] = employeeId;
    data['userId'] = userId;
    data['openAt'] = openAt;
    data['closeAt'] = closeAt;
    data['photo'] = photo;
    data['type'] = type;
    return data;
  }
}

class HelpReasonModel {
  String? title;
  String? description;
  bool? allowImageUpload;
  String? type;

  HelpReasonModel({
    this.title,
    this.description,
    this.allowImageUpload,
    this.type,
  });

  HelpReasonModel.fromJson(Map<String, dynamic> json) {
    title = json['title'];
    description = json['description'];
    allowImageUpload = json['allowImageUpload'];
    type = json['type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['title'] = title;
    data['description'] = description;
    data['allowImageUpload'] = allowImageUpload;
    data['type'] = type;
    return data;
  }
}

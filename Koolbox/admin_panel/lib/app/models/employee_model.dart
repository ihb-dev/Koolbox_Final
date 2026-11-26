// ignore_for_file: depend_on_referenced_packages
import 'package:cloud_firestore/cloud_firestore.dart';

class EmployeeModel {
  String? firstName;
  String? lastName;
  String? slug;
  String? id;
  String? email;
  String? password;
  String? loginType;
  String? roleId;
  String? profilePic;
  String? fcmToken;
  String? countryCode;
  String? phoneNumber;
  bool? isActive;
  bool? isOnline;
  Timestamp? createdAt;
  List<dynamic>? searchNameKeywords;
  List<dynamic>? searchEmailKeywords;

  EmployeeModel({
    this.firstName,
    this.lastName,
    this.slug,
    this.id,
    this.isActive,
    this.isOnline,
    this.email,
    this.password,
    this.loginType,
    this.roleId,
    this.profilePic,
    this.fcmToken,
    this.countryCode,
    this.phoneNumber,
    this.createdAt,
    this.searchNameKeywords,
    this.searchEmailKeywords,
  });

  String fullNameString() {
    String fullName = '${firstName ?? ''} ${lastName ?? ''}'.trim();
    return fullName.isEmpty ? "N/A" : fullName;
  }

  EmployeeModel.fromJson(Map<String, dynamic> json) {
    firstName = json['firstName'];
    lastName = json['lastName'];
    slug = json['slug'];
    id = json['id'];
    email = json['email'];
    password = json['password'];
    loginType = json['loginType'];
    roleId = json['roleId'];
    profilePic = json['profilePic'];
    fcmToken = json['fcmToken'];
    countryCode = json['countryCode'];
    phoneNumber = json['phoneNumber'];
    createdAt = json['createdAt'];
    isActive = json['isActive'];
    isOnline = json['isOnline'];
    searchNameKeywords = json['searchNameKeywords'] ?? [];
    searchEmailKeywords = json['searchEmailKeywords'] ?? [];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['slug'] = slug;
    data['id'] = id;
    data['email'] = email;
    data['loginType'] = loginType;
    data['roleId'] = roleId;
    data['profilePic'] = profilePic;
    data['fcmToken'] = fcmToken;
    data['countryCode'] = countryCode;
    data['phoneNumber'] = phoneNumber;
    data['createdAt'] = createdAt;
    data['isActive'] = isActive;
    data['isOnline'] = isOnline;
    data['searchNameKeywords'] = searchNameKeywords;
    data['searchEmailKeywords'] = searchEmailKeywords;
    return data;
  }
}

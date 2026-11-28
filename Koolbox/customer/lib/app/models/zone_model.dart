import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;

class ZoneModel {
  String? id;
  String? name;
  bool? status;
  bool? defaultZone;
  List<GeoPoint>? area;
  Timestamp? createdAt;

  ZoneModel({
    this.id,
    this.name,
    this.status,
    this.defaultZone,
    this.area,
    this.createdAt,
  });

  ZoneModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    status = json['status'];
    defaultZone = json['defaultZone'];
    if (json['area'] != null) {
      area = List<GeoPoint>.from(json['area']);
    } else {
      area = [];
    }
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['status'] = status;
    data['defaultZone'] = defaultZone;
    data['area'] = area;
    data['createdAt'] = createdAt;
    return data;
  }
}

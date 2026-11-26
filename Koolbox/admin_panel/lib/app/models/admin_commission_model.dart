class AdminCommission {
  String? value;
  bool? active;
  bool? isFix;

  AdminCommission({this.value, this.active, this.isFix});

  AdminCommission.fromJson(Map<String, dynamic> json) {
    value = json['value'];
    active = json['active'];
    isFix = json['isFix'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['value'] = value;
    data['active'] = active;
    data['isFix'] = isFix;
    return data;
  }
}

class TypeWiseAdminCommissionModel {
  AdminCommission? vendor;
  AdminCommission? driver;

  TypeWiseAdminCommissionModel({this.vendor, this.driver});

  TypeWiseAdminCommissionModel.fromJson(Map<String, dynamic> json) {
    vendor = json['admin_commission_vendor'] != null ? AdminCommission.fromJson(Map<String, dynamic>.from(json['admin_commission_vendor'])) : null;

    driver = json['admin_commission_driver'] != null ? AdminCommission.fromJson(Map<String, dynamic>.from(json['admin_commission_driver'])) : null;
  }

  Map<String, dynamic> toJson() {
    return {
      "admin_commission_vendor": vendor?.toJson(),
      "admin_commission_driver": driver?.toJson(),
    };
  }
}

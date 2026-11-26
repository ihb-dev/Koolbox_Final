// ignore_for_file: non_constant_identifier_names

class ConstantModel {
  String? jsonFileURL;
  String? notificationServerKey;
  String? webNotificationKey;
  String? clientIdForGoogleLogin;
  String? minimumAmountDeposit;
  String? minimumAmountWithdraw;
  String? minimumAmountToOrderAccept;
  String? referralAmount;
  String? privacyPolicy;
  String? termsAndConditions;
  String? aboutApp;
  String? customerAppColor;
  String? appName;
  String? countryCode;
  String? secondsForOrderCancel;
  String? restaurantAppColor;
  String? driverAppColor;
  String? customerAppMinVersion;
  String? restaurantAppMinVersion;
  String? driverAppMinVersion;
  bool? isVendorDocumentVerification;
  bool? isDriverDocumentVerification;
  bool? isSelfDelivery;
  bool? isDeliveryCharge;
  MapSettingModel? mapSettings;
  bool? isSubscriptionEnable;

  ConstantModel({
    this.jsonFileURL,
    this.notificationServerKey,
    this.webNotificationKey,
    this.privacyPolicy,
    this.termsAndConditions,
    this.minimumAmountDeposit,
    this.minimumAmountWithdraw,
    this.minimumAmountToOrderAccept,
    this.aboutApp,
    this.customerAppColor,
    this.appName,
    this.countryCode,
    this.secondsForOrderCancel,
    this.restaurantAppColor,
    this.driverAppColor,
    this.customerAppMinVersion,
    this.driverAppMinVersion,
    this.restaurantAppMinVersion,
    this.isVendorDocumentVerification,
    this.referralAmount,
    this.isDriverDocumentVerification,
    this.isSelfDelivery,
    this.mapSettings,
    this.isDeliveryCharge,
    this.isSubscriptionEnable,
    this.clientIdForGoogleLogin,
  });

  ConstantModel.fromJson(Map<String, dynamic> json) {
    jsonFileURL = json['jsonFileURL'] ?? '';
    notificationServerKey = json['notification_senderId'] ?? '';
    webNotificationKey = json['web_notification_key'] ?? '';
    privacyPolicy = json['privacyPolicy'] ?? '';
    termsAndConditions = json['termsAndConditions'] ?? '';
    minimumAmountDeposit = json['minimum_amount_deposit'] ?? "";
    referralAmount = json['referral_Amount'];
    minimumAmountWithdraw = json['minimum_amount_withdraw'] ?? "";
    minimumAmountToOrderAccept = json['minimumAmountToOrderAccept'] ?? "";
    aboutApp = json['aboutApp'] ?? '';
    customerAppColor = json['customerAppColor'] ?? '';
    appName = json['appName'] ?? '';
    countryCode = json['countryCode'] ?? '';
    secondsForOrderCancel = json['secondsForOrderCancel'];
    restaurantAppColor = json['restaurantAppColor'] ?? '';
    driverAppColor = json['driverAppColor'] ?? '';
    customerAppMinVersion = json['customerAppMinVersion'] ?? '';
    restaurantAppMinVersion = json['restaurantAppMinVersion'] ?? '';
    driverAppMinVersion = json['driverAppMinVersion'] ?? '';
    isVendorDocumentVerification = json['isVendorDocumentVerification'];
    isDriverDocumentVerification = json['isDriverDocumentVerification'];
    isSelfDelivery = json['isSelfDelivery'];
    isDeliveryCharge = json['isDeliveryCharge'];
    isSubscriptionEnable = json['isSubscriptionEnable'];
    clientIdForGoogleLogin = json['clientIdForGoogleLogin'];
    mapSettings = json["mapSettings"] == null ? null : MapSettingModel.fromJson(json["mapSettings"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['jsonFileURL'] = jsonFileURL ?? "";
    data['notification_senderId'] = notificationServerKey ?? "";
    data['web_notification_key'] = webNotificationKey ?? "";
    data['minimum_amount_deposit'] = minimumAmountDeposit ?? "";
    data['minimum_amount_withdraw'] = minimumAmountWithdraw ?? "";
    data['minimumAmountToOrderAccept'] = minimumAmountToOrderAccept ?? "";
    data['privacyPolicy'] = privacyPolicy ?? "";
    data['termsAndConditions'] = termsAndConditions ?? "";
    data['aboutApp'] = aboutApp ?? "";
    data['customerAppColor'] = customerAppColor ?? "";
    data['appName'] = appName ?? "";
    data['countryCode'] = countryCode ?? "";
    data['referral_Amount'] = referralAmount ?? "";
    data['secondsForOrderCancel'] = secondsForOrderCancel ?? "60";
    data['restaurantAppColor'] = restaurantAppColor ?? "";
    data['driverAppColor'] = driverAppColor ?? "";
    data['customerAppMinVersion'] = customerAppMinVersion ?? "";
    data['restaurantAppMinVersion'] = restaurantAppMinVersion ?? "";
    data['driverAppMinVersion'] = driverAppMinVersion ?? "";
    data['isVendorDocumentVerification'] = isVendorDocumentVerification;
    data['isDriverDocumentVerification'] = isDriverDocumentVerification;
    data['isSelfDelivery'] = isSelfDelivery;
    data['isDeliveryCharge'] = isDeliveryCharge;
    data['isSubscriptionEnable'] = isSubscriptionEnable;
    data['clientIdForGoogleLogin'] = clientIdForGoogleLogin;
    if (mapSettings != null) {
      data['mapSettings'] = mapSettings!.toJson();
    }
    return data;
  }
}

class MapSettingModel {
  String? googleMapKey;
  String? mapType;

  MapSettingModel({this.googleMapKey, this.mapType});

  MapSettingModel.fromJson(Map<String, dynamic> json) {
    googleMapKey = json['googleMapKey'];
    mapType = json['mapType'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['googleMapKey'] = googleMapKey;
    data['mapType'] = mapType;
    return data;
  }
}

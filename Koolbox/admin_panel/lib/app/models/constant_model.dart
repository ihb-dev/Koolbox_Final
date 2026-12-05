// ignore_for_file: non_constant_identifier_names

/// Allowlisted, non-secret application settings shared with the Admin Panel.
/// Service-account URLs, FCM server keys and payment credentials are not part
/// of this client model.
class ConstantModel {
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
  bool? isSubscriptionEnable;
  MapSettingModel? mapSettings;

  ConstantModel({
    this.webNotificationKey,
    this.clientIdForGoogleLogin,
    this.minimumAmountDeposit,
    this.minimumAmountWithdraw,
    this.minimumAmountToOrderAccept,
    this.referralAmount,
    this.privacyPolicy,
    this.termsAndConditions,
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
    this.isDriverDocumentVerification,
    this.isSelfDelivery,
    this.mapSettings,
    this.isDeliveryCharge,
    this.isSubscriptionEnable,
  });

  ConstantModel.fromJson(Map<String, dynamic> json) {
    webNotificationKey = json['webNotificationKey'] ?? '';
    privacyPolicy = json['privacyPolicy'] ?? '';
    termsAndConditions = json['termsAndConditions'] ?? '';
    minimumAmountDeposit = json['minimum_amount_deposit'] ?? '';
    referralAmount = json['referral_Amount'] ?? '';
    minimumAmountWithdraw = json['minimum_amount_withdraw'] ?? '';
    minimumAmountToOrderAccept = json['minimumAmountToOrderAccept'] ?? '';
    aboutApp = json['aboutApp'] ?? '';
    customerAppColor = json['customerAppColor'] ?? '';
    appName = json['appName'] ?? '';
    countryCode = json['countryCode'] ?? '';
    secondsForOrderCancel = json['secondsForOrderCancel'] ?? '60';
    restaurantAppColor = json['restaurantAppColor'] ?? '';
    driverAppColor = json['driverAppColor'] ?? '';
    customerAppMinVersion = json['customerAppMinVersion'] ?? '';
    restaurantAppMinVersion = json['restaurantAppMinVersion'] ?? '';
    driverAppMinVersion = json['driverAppMinVersion'] ?? '';
    isVendorDocumentVerification = json['isVendorDocumentVerification'] == true;
    isDriverDocumentVerification = json['isDriverDocumentVerification'] == true;
    isSelfDelivery = json['isSelfDelivery'] == true;
    isDeliveryCharge = json['isDeliveryCharge'] == true;
    isSubscriptionEnable = json['isSubscriptionEnable'] == true;
    clientIdForGoogleLogin = json['clientIdForGoogleLogin'] ?? '';
    mapSettings = json['mapSettings'] == null ? null : MapSettingModel.fromJson(json['mapSettings']);
  }

  /// The VAPID browser public key is intentionally read-only. This update map
  /// contains only server-validated, non-secret fields.
  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'minimum_amount_deposit': minimumAmountDeposit ?? '',
      'minimum_amount_withdraw': minimumAmountWithdraw ?? '',
      'minimumAmountToOrderAccept': minimumAmountToOrderAccept ?? '',
      'privacyPolicy': privacyPolicy ?? '',
      'termsAndConditions': termsAndConditions ?? '',
      'aboutApp': aboutApp ?? '',
      'customerAppColor': customerAppColor ?? '',
      'appName': appName ?? '',
      'countryCode': countryCode ?? '',
      'referral_Amount': referralAmount ?? '',
      'secondsForOrderCancel': secondsForOrderCancel ?? '60',
      'restaurantAppColor': restaurantAppColor ?? '',
      'driverAppColor': driverAppColor ?? '',
      'customerAppMinVersion': customerAppMinVersion ?? '',
      'restaurantAppMinVersion': restaurantAppMinVersion ?? '',
      'driverAppMinVersion': driverAppMinVersion ?? '',
      'isVendorDocumentVerification': isVendorDocumentVerification ?? false,
      'isDriverDocumentVerification': isDriverDocumentVerification ?? false,
      'isSelfDelivery': isSelfDelivery ?? false,
      'isDeliveryCharge': isDeliveryCharge ?? false,
      'isSubscriptionEnable': isSubscriptionEnable ?? false,
      'clientIdForGoogleLogin': clientIdForGoogleLogin ?? '',
    };
    if (mapSettings != null) data['mapSettings'] = mapSettings!.toJson();
    return data;
  }
}

class MapSettingModel {
  String? googleMapKey;
  String? mapType;

  MapSettingModel({this.googleMapKey, this.mapType});

  MapSettingModel.fromJson(Map<String, dynamic> json) {
    googleMapKey = json['googleMapKey'] ?? '';
    mapType = json['mapType'] ?? 'Google Map';
  }

  Map<String, dynamic> toJson() => {
        'googleMapKey': googleMapKey ?? '',
        'mapType': mapType ?? 'Google Map',
      };
}

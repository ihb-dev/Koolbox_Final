class RewardSettingModel {
  bool? isActive;
  String? pointsPerOrder;
  String? conversionRate;
  String? minRedemptionPoints;
  String? minOrderAmount;

  RewardSettingModel({
    this.isActive,
    this.pointsPerOrder,
    this.conversionRate,
    this.minRedemptionPoints,
    this.minOrderAmount,
  });

  RewardSettingModel.fromJson(Map<String, dynamic> json) {
    isActive = json['isActive'];
    pointsPerOrder = json['pointsPerOrder']?.toString();
    conversionRate = json['conversionRate']?.toString();
    minRedemptionPoints = json['minRedemptionPoints']?.toString();
    minOrderAmount = json['minOrderAmount']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['isActive'] = isActive;
    data['pointsPerOrder'] = pointsPerOrder;
    data['conversionRate'] = conversionRate;
    data['minRedemptionPoints'] = minRedemptionPoints;
    data['minOrderAmount'] = minOrderAmount;
    return data;
  }

  int get pointsPerOrderInt => int.tryParse(pointsPerOrder ?? '0') ?? 0;
  double get conversionRateDouble =>
      double.tryParse(conversionRate ?? '0') ?? 0.0;
  int get minRedemptionInt => int.tryParse(minRedemptionPoints ?? '0') ?? 0;
  double get minOrderAmountDouble =>
      double.tryParse(minOrderAmount ?? '0') ?? 0.0;
}

class BatchingSettingModel {
  bool? isActive;

  // Count limits
  String? maxOrdersPerDriver;
  String? minOrderAmountForBatching;

  // Distance gates — interpreted in the global app distance unit
  // (Constant.distanceType / Km or Miles, set in App Settings).
  String? restaurantPickupRadius;
  String? customerDropDetourRadius;
  String? driverToRestaurantRadius;

  // Time gates
  String? maxPrepTimeGapMinutes;

  BatchingSettingModel({
    this.isActive,
    this.maxOrdersPerDriver,
    this.minOrderAmountForBatching,
    this.restaurantPickupRadius,
    this.customerDropDetourRadius,
    this.driverToRestaurantRadius,
    this.maxPrepTimeGapMinutes,
  });

  BatchingSettingModel.fromJson(Map<String, dynamic> json) {
    isActive = json['isActive'];
    maxOrdersPerDriver = json['maxOrdersPerDriver']?.toString();
    minOrderAmountForBatching = json['minOrderAmountForBatching']?.toString();
    restaurantPickupRadius = json['restaurantPickupRadius']?.toString();
    customerDropDetourRadius = json['customerDropDetourRadius']?.toString();
    driverToRestaurantRadius = json['driverToRestaurantRadius']?.toString();
    maxPrepTimeGapMinutes = json['maxPrepTimeGapMinutes']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['isActive'] = isActive;
    data['maxOrdersPerDriver'] = maxOrdersPerDriver;
    data['minOrderAmountForBatching'] = minOrderAmountForBatching;
    data['restaurantPickupRadius'] = restaurantPickupRadius;
    data['customerDropDetourRadius'] = customerDropDetourRadius;
    data['driverToRestaurantRadius'] = driverToRestaurantRadius;
    data['maxPrepTimeGapMinutes'] = maxPrepTimeGapMinutes;
    return data;
  }
}

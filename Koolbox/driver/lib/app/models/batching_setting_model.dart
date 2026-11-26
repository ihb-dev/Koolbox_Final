class BatchingSettingModel {
  bool? isActive;
  String? maxOrdersPerDriver;
  String? minOrderAmountForBatching;
  String? restaurantPickupRadius;
  String? customerDropDetourRadius;
  String? driverToRestaurantRadius;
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

  int get maxOrdersPerDriverInt => int.tryParse(maxOrdersPerDriver ?? '1') ?? 1;
}

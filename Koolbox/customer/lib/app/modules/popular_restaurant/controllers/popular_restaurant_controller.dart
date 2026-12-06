import 'dart:developer' as developer;

import 'package:customer/app/models/cart_model.dart';
import 'package:customer/app/models/vendor_model.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/extension/string_extensions.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PopularRestaurantController extends GetxController {
  RxBool isLoading = true.obs;
  RxInt selectedType = 0.obs;

  RxString searchText = ''.obs;
  RxList<CartModel> cartItemsList = <CartModel>[].obs;
  Rx<TextEditingController> searchController = TextEditingController().obs;

  RxList<VendorModel> allTopRatedRestaurantList = <VendorModel>[].obs;
  RxList<VendorModel> vegRestaurantList = <VendorModel>[].obs;
  RxList<VendorModel> nonVegRestaurantList = <VendorModel>[].obs;

  RxList<VendorModel> filteredAllRestaurantList = <VendorModel>[].obs;
  RxList<VendorModel> filteredVegRestaurantList = <VendorModel>[].obs;
  RxList<VendorModel> filteredNonVegRestaurantList = <VendorModel>[].obs;

  @override
  void onInit() {
    topRatedRestaurants();
    super.onInit();
  }

  Future<void> topRatedRestaurants() async {
    isLoading.value = true;

    final allRestaurants = await FireStoreUtils.getAllRestaurant(
      latitude: Constant.currentLocation.value!.location!.latitude!.toDouble(),
      longitude:
          Constant.currentLocation.value!.location!.longitude!.toDouble(),
      radiusKm: Constant.restaurantRadius.toDouble(),
    );

    List<VendorModel> validRestaurants = allRestaurants.where((restaurant) {
      final reviewCount =
          double.tryParse(restaurant.reviewCount?.toString() ?? '0') ?? 0;
      final reviewSum =
          double.tryParse(restaurant.reviewSum?.toString() ?? '0') ?? 0.0;
      return reviewCount > 0 && reviewSum > 0;
    }).toList();

    validRestaurants.sort((a, b) {
      final aCount = double.tryParse(a.reviewCount?.toString() ?? '0') ?? 0;
      final bCount = double.tryParse(b.reviewCount?.toString() ?? '0') ?? 0;

      final aSum = double.tryParse(a.reviewSum?.toString() ?? '0') ?? 0.0;
      final bSum = double.tryParse(b.reviewSum?.toString() ?? '0') ?? 0.0;

      final aAvg = aCount > 0 ? (aSum / aCount) : 0.0;
      final bAvg = bCount > 0 ? (bSum / bCount) : 0.0;

      return bAvg.compareTo(aAvg);
    });

    allTopRatedRestaurantList.value = validRestaurants;

    vegRestaurantList.value =
        validRestaurants.where((r) => r.vendorType == "Veg").toList();

    nonVegRestaurantList.value =
        validRestaurants.where((r) => r.vendorType == "Non veg").toList();

    sortRestaurantList(allTopRatedRestaurantList);
    sortRestaurantList(vegRestaurantList);
    sortRestaurantList(nonVegRestaurantList);

    isLoading.value = false;
  }

  void sortRestaurantList(RxList<VendorModel> list) {
    list.sort((a, b) {
      bool aOpen = Constant.isRestaurantOpen(a);
      bool bOpen = Constant.isRestaurantOpen(b);

      if (aOpen && !bOpen) return -1; // a first
      if (!aOpen && bOpen) return 1; // b first
      return 0; // keep normal order
    });
  }

  void searchRestaurant(String value) {
    searchText.value = value.trim();
    if (searchText.value.isEmpty) {
      filteredAllRestaurantList.clear();
      filteredVegRestaurantList.clear();
      filteredNonVegRestaurantList.clear();
      return;
    }
    String query = searchText.value.toLowerCase();
    filteredAllRestaurantList.value =
        allTopRatedRestaurantList.where((restaurant) {
      return (restaurant.vendorName ?? '').toLowerCase().contains(query);
    }).toList();
    filteredVegRestaurantList.value = vegRestaurantList.where((restaurant) {
      return (restaurant.vendorName ?? '').toLowerCase().contains(query);
    }).toList();
    filteredNonVegRestaurantList.value =
        nonVegRestaurantList.where((restaurant) {
      return (restaurant.vendorName ?? '').toLowerCase().contains(query);
    }).toList();
  }

  int getCartItemCount() {
    try {
      return cartItemsList.length;
    } catch (e, stack) {
      developer.log("Error getting cart item count: $e", stackTrace: stack);
      return 0;
    }
  }
}

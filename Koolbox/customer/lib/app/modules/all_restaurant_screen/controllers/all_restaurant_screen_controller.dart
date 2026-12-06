import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:customer/app/models/cart_model.dart';
import 'package:customer/app/models/vendor_model.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/extension/string_extensions.dart';
import 'package:customer/services/database_helper.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

class AllRestaurantScreenController extends GetxController {
  RxBool isLoading = true.obs;
  RxList<VendorModel> allRestaurantList = <VendorModel>[].obs;
  RxList<VendorModel> vegRestaurantList = <VendorModel>[].obs;
  RxList<VendorModel> nonVegRestaurantList = <VendorModel>[].obs;
  RxList<VendorModel> topRatedRestaurantList = <VendorModel>[].obs;
  Rx<VendorModel> restaurantModel = VendorModel().obs;
  var selectedType = 0.obs;

  CartDatabaseHelper cartDatabaseHelper = CartDatabaseHelper();
  RxList<CartModel> cartItemsList = <CartModel>[].obs;
  Rx<TextEditingController> searchController = TextEditingController().obs;
  RxString searchText = ''.obs;
  RxList<VendorModel> filteredAllRestaurantList = <VendorModel>[].obs;
  RxList<VendorModel> filteredVegRestaurantList = <VendorModel>[].obs;
  RxList<VendorModel> filteredNonVegRestaurantList = <VendorModel>[].obs;
  RxList<VendorModel> filteredTopRatedRestaurantList = <VendorModel>[].obs;

  @override
  void onInit() {
    getData();
    super.onInit();
  }

  Future<void> getData() async {
    try {
      if (Constant.currentLocation.value?.location == null) {
        developer.log("❌ Location is NULL. Skipping fetch.");
        return;
      }

      if (Constant.isZoneAvailable.value) {
        await getNearbyRestaurant();
      } else {
        allRestaurantList.clear();
      }
      isLoading.value = false;
    } catch (e, stack) {
      developer.log("❌ Error in getData: $e", stackTrace: stack);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getNearbyRestaurant() async {
    try {
      if (!Constant.isZoneAvailable.value || Constant.selectedZone == null) {
        developer.log("❌ Zone not available");
        allRestaurantList.clear();
        return;
      }
      developer.log("📍 Selected Zone: ${Constant.selectedZone!.name}");
      List<VendorModel> allRestaurants = await FireStoreUtils.getAllRestaurant(
        latitude:
            Constant.currentLocation.value!.location!.latitude!.toDouble(),
        longitude:
            Constant.currentLocation.value!.location!.longitude!.toDouble(),
        radiusKm: Constant.restaurantRadius.toDouble(),
      );

      developer.log("📦 Total Restaurants in Radius: ${allRestaurants.length}");
      List<VendorModel> zoneRestaurants = [];
      for (var restaurant in allRestaurants) {
        if (restaurant.position?.geoPoint == null) {
          developer.log("⚠️ ${restaurant.vendorName} → GeoPoint missing");
          continue;
        }

        GeoPoint point = restaurant.position!.geoPoint!;
        developer.log(
            "📍 Checking Restaurant: ${restaurant.vendorName} | lat:${point.latitude} lng:${point.longitude}");

        bool insideZone = Constant.isPointInPolygon(
            LatLng(restaurant.address!.location!.latitude!,
                restaurant.address!.location!.longitude!),
            Constant.selectedZone!.area!);
        developer.log(insideZone
            ? "✅ ${restaurant.vendorName} inside zone"
            : "❌ ${restaurant.vendorName} outside zone");
        if (insideZone) {
          zoneRestaurants.add(restaurant);
        }
      }
      developer.log("🎯 Final Restaurants in Zone: ${zoneRestaurants.length}");
      allRestaurantList.value = zoneRestaurants;
      sortRestaurantsByPriority();
      vegRestaurantList.value =
          allRestaurantList.where((e) => e.vendorType == "Veg").toList();
      nonVegRestaurantList.value =
          allRestaurantList.where((e) => e.vendorType == "Non veg").toList();
      topRatedRestaurants();
      allRestaurantList.refresh();
    } catch (e) {
      developer.log("❌ Error in getNearbyRestaurant: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void sortRestaurantsByPriority() {
    allRestaurantList.sort((a, b) {
      final bool aOpen = Constant.isRestaurantOpen(a);
      final bool bOpen = Constant.isRestaurantOpen(b);

      // ✅ Open restaurants first
      if (aOpen && !bOpen) return -1;
      if (!aOpen && bOpen) return 1;

      return 0; // same status
    });

    allRestaurantList.refresh();
  }

  // int _restaurantPriority(bool isOpen, bool isNearby) {
  //   if (isOpen && isNearby) return 0; // 1️⃣ Nearby + Open
  //   if (isOpen && !isNearby) return 1; // 2️⃣ Open (far)
  //   if (!isOpen && isNearby) return 2; // 3️⃣ Nearby + Closed
  //   return 3; // 4️⃣ Closed (far)
  // }

  Future<void> topRatedRestaurants() async {
    List<VendorModel> validRestaurants = allRestaurantList.where((restaurant) {
      final reviewCount =
          double.tryParse(restaurant.reviewCount?.toString() ?? '0') ?? 0;
      return reviewCount > 0;
    }).toList();

    validRestaurants.sort((a, b) {
      final aCount = double.tryParse(a.reviewCount?.toString() ?? '0') ?? 0;
      final bCount = double.tryParse(b.reviewCount?.toString() ?? '0') ?? 0;

      final aSum = double.tryParse(a.reviewSum?.toString() ?? '0') ?? 0.0;
      final bSum = double.tryParse(b.reviewSum?.toString() ?? '0') ?? 0.0;

      final aAvg = aCount > 0 ? (aSum / aCount) : 0.0;
      final bAvg = bCount > 0 ? (bSum / bCount) : 0.0;

      return bAvg.compareTo(aAvg); // Descending order
    });

    topRatedRestaurantList.value = validRestaurants;
  }

  int getCartItemCount() {
    try {
      return cartItemsList.length;
    } catch (e, stack) {
      developer.log("Error getting cart item count: $e", stackTrace: stack);
      return 0;
    }
  }

  void searchRestaurant(String value) {
    searchText.value = value.trim();
    if (searchText.value.isEmpty) {
      filteredAllRestaurantList.clear();
      filteredVegRestaurantList.clear();
      filteredNonVegRestaurantList.clear();
      filteredTopRatedRestaurantList.clear();
      return;
    }
    String query = searchText.value.toLowerCase();
    filteredAllRestaurantList.value = allRestaurantList.where((restaurant) {
      return (restaurant.vendorName ?? '').toLowerCase().contains(query);
    }).toList();
    filteredVegRestaurantList.value = vegRestaurantList.where((restaurant) {
      return (restaurant.vendorName ?? '').toLowerCase().contains(query);
    }).toList();
    filteredNonVegRestaurantList.value =
        nonVegRestaurantList.where((restaurant) {
      return (restaurant.vendorName ?? '').toLowerCase().contains(query);
    }).toList();
    filteredTopRatedRestaurantList.value =
        topRatedRestaurantList.where((restaurant) {
      return (restaurant.vendorName ?? '').toLowerCase().contains(query);
    }).toList();
  }
}

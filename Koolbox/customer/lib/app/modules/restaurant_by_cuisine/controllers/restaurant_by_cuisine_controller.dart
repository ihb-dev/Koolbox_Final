import 'dart:developer';
import 'package:customer/app/models/cart_model.dart';
import 'package:customer/app/models/cuisine_model.dart';
import 'package:customer/app/models/vendor_model.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/extension/string_extensions.dart';
import 'package:customer/services/database_helper.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

class RestaurantByCuisineController extends GetxController {
  RxBool isLoading = true.obs;

  CartDatabaseHelper cartDatabaseHelper = CartDatabaseHelper();
  RxList<CartModel> cartItemsList = <CartModel>[].obs;

  Rx<CuisineModel> cuisineModel = CuisineModel().obs;
  RxList<VendorModel> restaurantList = <VendorModel>[].obs;
  RxList<VendorModel> vegRestaurantList = <VendorModel>[].obs;
  RxList<VendorModel> nonVegRestaurantList = <VendorModel>[].obs;
  Rx<TextEditingController> searchController = TextEditingController().obs;
  RxString searchText = ''.obs;
  RxList<VendorModel> filteredRestaurantList = <VendorModel>[].obs;
  RxList<VendorModel> filteredVegRestaurantList = <VendorModel>[].obs;
  RxList<VendorModel> filteredNonVegRestaurantList = <VendorModel>[].obs;

  var selectedType = 0.obs;

  @override
  void onInit() {
    getArguments();
    super.onInit();
  }

  Future<void> getArguments() async {
    dynamic arguments = Get.arguments;
    if (arguments != null) {
      cuisineModel.value = arguments['cuisineModel'];
      log("====> ${cuisineModel.value.id}");
      List<VendorModel> allRestaurants =
          await FireStoreUtils.getRestaurantByCuisine(
        cuisineModel.value.id.toString(),
        latitude:
            Constant.currentLocation.value!.location!.latitude!.toDouble(),
        longitude:
            Constant.currentLocation.value!.location!.longitude!.toDouble(),
        radiusKm: Constant.restaurantRadius.toDouble(),
      );
      log("📦 Total Restaurants in Radius: ${allRestaurants.length}");

      List<VendorModel> zoneRestaurants = [];
      if (Constant.isZoneAvailable.value && Constant.selectedZone != null) {
        for (var restaurant in allRestaurants) {
          if (restaurant.position?.geoPoint == null) {
            log("⚠️ ${restaurant.vendorName} → GeoPoint missing");
            continue;
          }
          bool insideZone = Constant.isPointInPolygon(
            LatLng(restaurant.address!.location!.latitude!,
                restaurant.address!.location!.longitude!),
            Constant.selectedZone!.area!,
          );
          log(insideZone
              ? "✅ ${restaurant.vendorName} inside zone"
              : "❌ ${restaurant.vendorName} outside zone");
          if (insideZone) {
            zoneRestaurants.add(restaurant);
          }
        }
      }
      restaurantList.value = zoneRestaurants;
      log("🎯 Final Restaurants in Zone: ${restaurantList.length}");
      filterRestaurants();
    } else {
      log("Error in fetching restaurant by cuisine");
    }
    getData();
    isLoading.value = false;
  }

  Future<void> getData() async {
    if (FireStoreUtils.getCurrentUid() != null) {
      cartItemsList.value = await cartDatabaseHelper
          .getAllCartItems(FireStoreUtils.getCurrentUid().toString());
    }
  }

  void filterRestaurants() {
    isLoading.value = true;
    vegRestaurantList.value = restaurantList
        .where((restaurant) =>
            restaurant.vendorType?.toLowerCase() == "veg" ||
            restaurant.vendorType?.toLowerCase() == "both")
        .toList();

    nonVegRestaurantList.value = restaurantList
        .where((restaurant) =>
            restaurant.vendorType?.toLowerCase() == "non veg" ||
            restaurant.vendorType?.toLowerCase() == "both")
        .toList();

    sortRestaurantList(restaurantList);
    sortRestaurantList(vegRestaurantList);
    sortRestaurantList(nonVegRestaurantList);
    isLoading.value = false;
  }

  int getCartItemCount() {
    try {
      return cartItemsList.length;
    } catch (e, stack) {
      log("Error getting cart item count: $e", stackTrace: stack);
      return 0;
    }
  }

  void sortRestaurantList(RxList<VendorModel> list) {
    list.sort((a, b) {
      bool aOpen = Constant.isRestaurantOpen(a);
      bool bOpen = Constant.isRestaurantOpen(b);

      if (aOpen && !bOpen) return -1;
      if (!aOpen && bOpen) return 1;
      return 0;
    });
  }

  void searchRestaurant(String value) {
    searchText.value = value.trim();
    if (searchText.value.isEmpty) {
      filteredRestaurantList.clear();
      filteredVegRestaurantList.clear();
      filteredNonVegRestaurantList.clear();
      return;
    }
    String query = searchText.value.toLowerCase();
    filteredRestaurantList.value = restaurantList.where((restaurant) {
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
}

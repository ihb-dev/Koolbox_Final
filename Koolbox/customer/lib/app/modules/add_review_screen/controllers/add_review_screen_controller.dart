import 'package:customer/app/models/order_model.dart';
import 'package:customer/app/models/product_model.dart';
import 'package:customer/app/models/vendor_model.dart';
import 'package:customer/app/models/review_model.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddReviewScreenController extends GetxController {
  RxBool isLoading = false.obs;
  // Defaults to false. Flipped to true only once a review for the
  // current order is successfully fetched from Firestore. Drives the
  // Submit button's disabled state.
  RxBool isAlreadyAddReview = false.obs;
  RxDouble rating = 0.0.obs;
  Rx<TextEditingController> reviewController = TextEditingController().obs;

  Rx<OrderModel> bookingModel = OrderModel().obs;
  Rx<ReviewModel> reviewModel = ReviewModel().obs;
  Rx<VendorModel> restaurantModel = VendorModel().obs;
  RxList<ProductModel> productList = <ProductModel>[].obs;

  @override
  void onInit() {
    getArguments();
    super.onInit();
  }

  Future<void> getArguments() async {
    dynamic argumentData = Get.arguments;
    if (argumentData != null) {
      bookingModel.value = argumentData["bookingModel"];
    }
    final restaurant = await FireStoreUtils.getRestaurant(
        bookingModel.value.vendorId.toString());
    if (restaurant != null) {
      restaurantModel.value = restaurant;
    }

    final review = await FireStoreUtils.getRestaurantReview(
        bookingModel.value.id.toString());
    if (review != null) {
      isAlreadyAddReview.value = true;
      reviewModel.value = review;
      rating.value = double.parse(reviewModel.value.rating.toString());
      reviewController.value.text = reviewModel.value.comment.toString();
    }

    for (var item in bookingModel.value.items!) {
      final product =
          await FireStoreUtils.getProductByID(item.productId.toString());

      if (product != null) {
        productList.add(product);
      }
    }

    isLoading.value = false;
  }
}

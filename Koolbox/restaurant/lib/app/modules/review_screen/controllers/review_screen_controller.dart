import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:restaurant/app/models/review_model.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/utils/fire_store_utils.dart';

class ReviewScreenController extends GetxController {
  RxList<ReviewModel> reviewList = <ReviewModel>[].obs;
  RxBool isLoading = false.obs;
  RxInt visibleItemCount = 8.obs;
  ScrollController scrollController = ScrollController();

  @override
  void onInit() {
    getReview();
    scrollController.addListener(() {
      if (scrollController.position.pixels ==
          scrollController.position.maxScrollExtent) {
        reviewLoad();
      }
    });
    super.onInit();
  }

  void reviewLoad() {
    if (visibleItemCount.value < reviewList.length) {
      visibleItemCount.value += 8;
    }
  }

  Future<void> getReview() async {
    isLoading.value = true;
    try {
      final value = await FireStoreUtils.getRestaurantReview(
          Constant.ownerModel!.vendorId.toString());
      print("Review Data: ${value!.length}");
      reviewList.assignAll(value);
    } catch (e) {
      print(e);
    }
    isLoading.value = false;
  }
}

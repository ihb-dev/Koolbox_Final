import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:restaurant/app/models/owner_model.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant/show_toast_dialogue.dart';
import 'package:restaurant/utils/fire_store_utils.dart';

import '../../../models/vendor_model.dart';

class ProfileScreenController extends GetxController {
  Rx<OwnerModel> ownerModel = OwnerModel().obs;
  Rx<VendorModel> vendorModel = VendorModel().obs;
  RxBool isSelfDelivery = false.obs;

  @override
  void onInit() {
    getData();
    super.onInit();
  }

  Future<void> getData() async {
    try {
      ownerModel.value = Constant.ownerModel!;
      if (Constant.ownerModel!.vendorId != null &&
          Constant.ownerModel!.vendorId!.isNotEmpty) {
        vendorModel.value = Constant.vendorModel!;
      }

      isSelfDelivery.value = Constant.vendorModel?.isSelfDelivery ?? false;
      update();
    } catch (e, stack) {
      if (kDebugMode) {
        developer.log('Error fetching owner data: $e',
            error: e, stackTrace: stack);
      }
    }
  }

  Future<void> isSelfDeliveryRestaurant() async {
    try {
      Constant.vendorModel?.isSelfDelivery = isSelfDelivery.value;
      await FireStoreUtils.updateRestaurant(Constant.vendorModel!);
    } catch (e, stack) {
      developer.log(
        'Error updating self delivery status: ',
        error: e,
        stackTrace: stack,
      );
      ShowToastDialog.toast("Failed to update status.".tr);
    }
  }

  bool get isSubscriptionActive {
    if (ownerModel.value.subscriptionPlanId == null ||
        ownerModel.value.subscriptionPlanId!.isEmpty) {
      return false;
    }
    if (ownerModel.value.subscriptionExpiryDate == null) {
      return true;
    }
    return ownerModel.value.subscriptionExpiryDate!
        .toDate()
        .isAfter(DateTime.now());
  }

  bool get showSelfDelivery {
    if (Constant.isSubscriptionEnable == true) {
      return isSubscriptionActive &&
          Constant.isSelfDelivery == true &&
          (ownerModel.value.subscriptionPlan?.isSelfDelivery ?? false);
    } else {
      return Constant.isSelfDelivery == true;
    }
  }

  bool get showSelfDeliveryDriver {
    if (Constant.vendorModel == null) {
      return false;
    }
    if (Constant.isSubscriptionEnable == true) {
      return isSubscriptionActive &&
          Constant.isSelfDelivery == true &&
          (Constant.vendorModel?.isSelfDelivery ?? false) &&
          (ownerModel.value.subscriptionPlan?.isSelfDelivery ?? false);
    } else {
      return Constant.isSelfDelivery == true &&
          (Constant.vendorModel?.isSelfDelivery ?? false);
    }
  }

  Future<void> deleteUserAccount() async {
    // This client-side cascade used to delete drivers, vendors, and the owner
    // directly, bypassing wallet settlement and order-history safeguards.
    // Account removal now requires a dedicated server-side cascade workflow.
    ShowToastDialog.toast(
      "Account removal is temporarily unavailable. Please contact support so active orders and wallet balances can be resolved safely."
          .tr,
    );
  }
}

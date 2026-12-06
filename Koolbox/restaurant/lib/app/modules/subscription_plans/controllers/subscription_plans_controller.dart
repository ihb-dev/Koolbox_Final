import 'package:get/get.dart';
import 'package:restaurant/app/models/subscription_plan_model.dart';
import 'package:restaurant/constant/show_toast_dialogue.dart';
import 'package:restaurant/utils/fire_store_utils.dart';

/// Loads the subscription catalogue only. Entitlement changes are deliberately
/// disabled in the client until a business-approved, server-verified payment
/// flow exists; client callbacks must never grant subscriptions.
class SubscriptionPlansController extends GetxController {
  final RxBool isLoading = true.obs;
  final RxList<SubscriptionPlanModel> subscriptionPlanList =
      <SubscriptionPlanModel>[].obs;
  final Rx<SubscriptionPlanModel> selectedSubscription =
      SubscriptionPlanModel().obs;

  @override
  void onInit() {
    super.onInit();
    getSubscriptionPlans();
  }

  Future<void> getSubscriptionPlans() async {
    isLoading.value = true;
    try {
      subscriptionPlanList.value = await FireStoreUtils.getSubscription();
    } catch (_) {
      subscriptionPlanList.clear();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> completeSubscription() async {
    ShowToastDialog.toast(
      "Subscription activation is disabled until payment is verified by the server."
          .tr,
    );
  }
}

import 'package:customer/app/models/reward_setting_model.dart';
import 'package:customer/app/models/reward_transaction_model.dart';
import 'package:customer/app/models/user_model.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:get/get.dart';

class MyRewardsController extends GetxController {
  RxBool isLoading = true.obs;
  RxBool isRedeeming = false.obs;

  Rx<UserModel> userModel = UserModel().obs;
  Rx<RewardSettingModel> rewardSetting = RewardSettingModel().obs;
  RxList<RewardTransactionModel> transactions = <RewardTransactionModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> loadAll() async {
    isLoading.value = true;
    await Future.wait([_loadUser(), _loadSetting(), _loadTransactions()]);
    isLoading.value = false;
  }

  Future<void> _loadUser() async {
    final uid = FireStoreUtils.getCurrentUid();
    if (uid == null) return;
    final user = await FireStoreUtils.getUserProfile(uid);
    if (user != null) userModel.value = user;
  }

  Future<void> _loadSetting() async {
    final setting = await FireStoreUtils.getRewardSetting();
    if (setting != null) rewardSetting.value = setting;
  }

  Future<void> _loadTransactions() async {
    transactions.value = await FireStoreUtils.getRewardTransactions();
  }

  int get currentPoints =>
      int.tryParse(userModel.value.rewardPoints ?? '0') ?? 0;

  double get equivalentAmount {
    final rate = rewardSetting.value.conversionRateDouble;
    if (rate <= 0) return 0;
    return currentPoints / rate;
  }

  bool get isRewardEnabled => rewardSetting.value.isActive == true;

  bool get canRedeem {
    if (!isRewardEnabled) return false;
    final minPts = rewardSetting.value.minRedemptionInt;
    return currentPoints >= minPts && currentPoints > 0;
  }

  /// Converts the customer's entire reward balance into wallet credit
  /// in one shot. Used by the simplified single-button redeem dialog.
  Future<void> redeemAll() async {
    if (isRedeeming.value) return;
    final pts = currentPoints;
    if (pts <= 0) {
      ShowToastDialog.showToast("You don't have any points to convert.".tr);
      return;
    }
    if (pts < rewardSetting.value.minRedemptionInt) {
      ShowToastDialog.showToast(
        "Minimum ${rewardSetting.value.minRedemptionInt} points required to redeem."
            .tr,
      );
      return;
    }
    isRedeeming.value = true;
    ShowToastDialog.showLoader("Please wait..".tr);
    try {
      final credited = await FireStoreUtils.redeemPointsToWallet(
        pointsToRedeem: pts,
        setting: rewardSetting.value,
      );
      if (credited == null) {
        ShowToastDialog.showToast(
            "Reward-to-wallet redemption is temporarily unavailable.".tr);
        return;
      }
      await loadAll();
      ShowToastDialog.showToast(
          "Successfully converted $pts points to wallet!".tr);
    } finally {
      isRedeeming.value = false;
      ShowToastDialog.closeLoader();
    }
  }
}

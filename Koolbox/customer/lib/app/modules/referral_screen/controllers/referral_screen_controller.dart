import 'package:customer/app/models/referral_model.dart';
import 'package:customer/app/models/user_model.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:get/get.dart';
import 'package:customer/constant/constant.dart';

class ReferralScreenController extends GetxController {
  RxBool isLoading = true.obs;
  Rx<ReferralModel> referralModel = ReferralModel().obs;
  Rx<UserModel> userModel = UserModel().obs;

  @override
  void onInit() {
    getReferralCode();
    super.onInit();
  }

  Future<void> getReferralCode() async {
    final referral = await FireStoreUtils.getReferral();
    if (referral != null) {
      referralModel.value = referral;
      isLoading.value = false;
    }
  }

  Future<void> createReferEarnCode() async {
    isLoading.value = true;
    final user = await FireStoreUtils.getUserProfile(
        FireStoreUtils.getCurrentUid().toString());
    if (user != null) {
      userModel.value = user;
    }

    String firstTwoChar = userModel.value.slug!.substring(0, 2).toUpperCase();

    await FireStoreUtils.referralAdd(ReferralModel(
      userId: FireStoreUtils.getCurrentUid(),
      role: Constant.user,
      referralRole: "",
      referralBy: "",
      referralCode: Constant.getReferralCode(firstTwoChar),
    ));
    await getReferralCode();
    isLoading.value = false;
  }
}

import 'package:get/get.dart';
import 'package:restaurant/app/models/subscription_history_model.dart';
import 'package:restaurant/constant/collection_name.dart';
import 'package:restaurant/utils/fire_store_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class YourSubscriptionController extends GetxController {
  RxBool isLoading = true.obs;
  RxList<SubscriptionHistoryModel> subscriptionHistory =
      <SubscriptionHistoryModel>[].obs;

  @override
  void onInit() {
    getSubscription();
    super.onInit();
  }

  Future<void> getSubscription() async {
    try {
      isLoading.value = true;

      QuerySnapshot snapshot = await FireStoreUtils.fireStore
          .collection(CollectionName.subscriptionHistory)
          .where("ownerId", isEqualTo: FireStoreUtils.getCurrentUid())
          .orderBy("createdAt", descending: true)
          .get();

      subscriptionHistory.value = snapshot.docs
          .map((doc) => SubscriptionHistoryModel.fromJson(
              doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print("Subscription fetch error: $e");
    } finally {
      isLoading.value = false;
    }
  }
}

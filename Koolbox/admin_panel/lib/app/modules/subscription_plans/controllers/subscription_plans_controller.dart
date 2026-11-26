import 'dart:developer';
import 'dart:io';

import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/subscription_plan_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:image_picker/image_picker.dart';

class SubscriptionPlansController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();
  RxString title = "Subscription Plans".tr.obs;

  RxBool isLoading = true.obs;
  RxBool isEditing = false.obs;
  RxString editingId = "".obs;

  Rx<TextEditingController> titleController = TextEditingController().obs;
  Rx<TextEditingController> descriptionController = TextEditingController().obs;
  Rx<TextEditingController> totalProductController = TextEditingController().obs;
  Rx<TextEditingController> totalOrdersController = TextEditingController().obs;
  Rx<TextEditingController> priceController = TextEditingController().obs;
  Rx<TextEditingController> expireDaysController = TextEditingController().obs;
  Rx<TextEditingController> imageController = TextEditingController().obs;
  Rx<File> imageFile = File('').obs;
  RxString mimeType = 'image/png'.obs;
  RxBool isImageUpdated = false.obs;
  RxString imageURL = "".obs;

  RxString subscriptionType = "free".obs;
  RxBool isSelfDelivery = false.obs;
  RxBool isAdminCommissionDeduct = false.obs;
  RxBool isActive = true.obs;

  var currentPage = 1.obs;
  var startIndex = 1.obs;
  var endIndex = 1.obs;
  var totalPage = 1.obs;
  RxString totalItemPerPage = '0'.obs;

  RxList<SubscriptionPlanModel> subscriptionPlanList = <SubscriptionPlanModel>[].obs;
  Rx<SubscriptionPlanModel> subscriptionModel = SubscriptionPlanModel().obs;

  // ────────────────────── Overview / KPI stats ───────────────────────
  //
  // Computed once per `getData()` call by walking the entire
  // `subscription_history` collection in a single read and aggregating
  // by the plan id embedded in each history doc. Cheaper than a
  // per-plan count() query (which would be N round trips) and gives us
  // both subscriber counts AND revenue in the same pass.

  /// Plan id → number of times the plan has been purchased.
  final RxMap<String, int> planSubscriberCount = <String, int>{}.obs;

  /// Plan id → total revenue collected from that plan.
  /// Free plans always evaluate to 0.0 here.
  final RxMap<String, double> planRevenue = <String, double>{}.obs;

  /// Across-all-plans totals shown in the KPI tile row.
  final RxInt totalSubscribers = 0.obs;
  final RxDouble totalRevenue = 0.0.obs;
  final RxInt activePlanCount = 0.obs;

  /// True while the subscription_history aggregate is being computed.
  /// The KPI tiles render `—` until this flips to false.
  final RxBool isOverviewLoading = true.obs;

  @override
  void onInit() {
    totalItemPerPage.value = Constant.numOfPageIemList.first;
    getData();
    super.onInit();
  }

  Future<void> getData() async {
    // Make sure the currency model is in memory before any
    // `Constant.amountShow(...)` call below is evaluated. Currency is
    // normally loaded by the dashboard controller, but support / direct
    // navigations can land here without ever touching the dashboard,
    // leaving `Constant.currencyModel` null — in which case
    // `amountShow` silently returns "" and Price / Revenue columns
    // appear blank.
    if (Constant.currencyModel == null) {
      await Constant.getCurrencyData();
    }

    await FireStoreUtils.getSubscription().then(
      (value) {
        subscriptionPlanList.value = value;
        activePlanCount.value = value.where((p) => p.status == true).length;
      },
    );
    // Kick the overview stats off in parallel — the table renders as
    // soon as the plan list arrives; the KPI tiles fill in once the
    // aggregate finishes.
    _loadOverviewStats();
    isLoading.value = false;
  }

  /// Walks `subscription_history` once and builds the per-plan
  /// subscriber / revenue maps + the across-all-plans totals.
  ///
  /// We embed the plan snapshot inside each history doc, so we don't
  /// need to join back to `subscription_plans` — `subscriptionPlan.id`
  /// and `subscriptionPlan.price` are already on the history record.
  Future<void> _loadOverviewStats() async {
    isOverviewLoading.value = true;
    try {
      final snap = await FirebaseFirestore.instance.collection(CollectionName.subscriptionHistory).get();

      final Map<String, int> counts = {};
      final Map<String, double> revenue = {};
      double grandRevenue = 0.0;

      for (final doc in snap.docs) {
        final data = doc.data();
        final planMap = data['subscriptionPlan'];
        if (planMap is! Map) continue;

        final String? planId = planMap['id']?.toString();
        if (planId == null || planId.isEmpty) continue;

        counts[planId] = (counts[planId] ?? 0) + 1;

        // Price is stored as a string on the plan ("0", "200", etc.).
        // Free plans contribute 0; bad/missing values default to 0 too.
        final double price = double.tryParse(planMap['price']?.toString() ?? '0') ?? 0.0;
        revenue[planId] = (revenue[planId] ?? 0.0) + price;
        grandRevenue += price;
      }

      planSubscriberCount.value = counts;
      planRevenue.value = revenue;
      totalSubscribers.value = snap.docs.length;
      totalRevenue.value = grandRevenue;
    } catch (e) {
      log('SubscriptionPlansController._loadOverviewStats error: $e');
      planSubscriberCount.clear();
      planRevenue.clear();
      totalSubscribers.value = 0;
      totalRevenue.value = 0.0;
    } finally {
      isOverviewLoading.value = false;
    }
  }

  /// Convenience accessors used by the view — avoid having Obx blocks
  /// reach into the maps directly with all the null-safe boilerplate.
  int subscribersFor(String? planId) => planId == null ? 0 : (planSubscriberCount[planId] ?? 0);

  double revenueFor(String? planId) => planId == null ? 0.0 : (planRevenue[planId] ?? 0.0);

  void getArgument(SubscriptionPlanModel subscription) {
    subscriptionModel.value = subscription;
    isEditing.value = true;
    editingId.value = subscriptionModel.value.id!;
    subscriptionModel.value.createdAt = subscription.createdAt;
    titleController.value.text = subscriptionModel.value.title!;
    descriptionController.value.text = subscriptionModel.value.description!;
    imageController.value.text = subscriptionModel.value.image!;
    totalProductController.value.text = subscriptionModel.value.totalProducts!;
    totalOrdersController.value.text = subscriptionModel.value.totalOrders!;
    priceController.value.text = subscriptionModel.value.price!;
    expireDaysController.value.text = subscriptionModel.value.expireDays!;
    imageURL.value = subscriptionModel.value.image!;
    subscriptionType.value = subscriptionModel.value.type!;
    isActive.value = subscriptionModel.value.status!;
    isSelfDelivery.value = subscriptionModel.value.isSelfDelivery!;
    isAdminCommissionDeduct.value = subscriptionModel.value.isAdminCommissionDeduct!;
  }

  Future<void> addSubscriptionPlan() async {
    Constant.waitingLoader();
    try {
      subscriptionModel.value.id = Constant.getUuid();
      subscriptionModel.value.title = titleController.value.text;
      subscriptionModel.value.description = descriptionController.value.text;
      if (imageFile.value.path.isNotEmpty && imageFile.value.path != "") {
        String url = await FireStoreUtils.uploadPic(PickedFile(imageFile.value.path), "Subscription_Plan", "${subscriptionModel.value.id}", mimeType.value);
        subscriptionModel.value.image = url;
      }
      subscriptionModel.value.price = subscriptionType.value == "free" ? "0" : priceController.value.text;
      subscriptionModel.value.expireDays = expireDaysController.value.text;
      subscriptionModel.value.totalProducts = totalProductController.value.text;
      subscriptionModel.value.totalOrders = totalOrdersController.value.text;
      subscriptionModel.value.isSelfDelivery = isSelfDelivery.value;
      subscriptionModel.value.isAdminCommissionDeduct = isAdminCommissionDeduct.value;
      subscriptionModel.value.status = isActive.value;
      subscriptionModel.value.type = subscriptionType.value;
      subscriptionModel.value.createdAt = Timestamp.now();

      await FireStoreUtils.addSubscriptionPlan(subscriptionModel.value).then((value) {
        if (value == true) {
          Get.back();
          getData();
          ShowToastDialog.closeLoader();
          ShowToastDialog.successToast("Subscription Plan Added Successfully.".tr);
          setDefaultData();
        }
      });
    } catch (e) {
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    } finally {
      Get.back();
    }
  }

  Future<void> updateSubscriptionPlan() async {
    Constant.waitingLoader();
    subscriptionModel.value.id = editingId.value;
    subscriptionModel.value.title = titleController.value.text.trim();
    subscriptionModel.value.description = descriptionController.value.text.trim();
    subscriptionModel.value.price = subscriptionType.value == "free" ? "0" : priceController.value.text.trim();
    subscriptionModel.value.totalOrders = totalOrdersController.value.text.trim();
    subscriptionModel.value.totalProducts = totalProductController.value.text.trim();
    subscriptionModel.value.expireDays = expireDaysController.value.text.trim();
    subscriptionModel.value.isSelfDelivery = isSelfDelivery.value;
    subscriptionModel.value.status = isActive.value;
    subscriptionModel.value.type = subscriptionType.value;
    subscriptionModel.value.isAdminCommissionDeduct = isAdminCommissionDeduct.value;
    if (imageFile.value.path.isNotEmpty) {
      String? downloadUrl = await FireStoreUtils.uploadPic(PickedFile(imageFile.value.path), "Subscription_Plan", editingId.value, mimeType.value);
      subscriptionModel.value.image = downloadUrl;
    }

    bool isSaved = await FireStoreUtils.updateSubscriptionPlan(subscriptionModel.value);
    if (isSaved) {
      Get.back();
      Get.back();
      getData();
      ShowToastDialog.successToast("Subscription Plan Updated Successfully.".tr);
    } else {
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
      Get.back();
    }
  }

  Future<void> removeSubscriptionPlan(SubscriptionPlanModel subscriptionModel) async {
    Constant.waitingLoader();
    try {
      await FirebaseFirestore.instance.collection(CollectionName.subscriptionPlans).doc(subscriptionModel.id).delete();
      ShowToastDialog.successToast("Subscription Plan deleted successfully.".tr);
      getData();
    } catch (e) {
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    } finally {
      Get.back();
    }
  }

  void setDefaultData() {
    titleController.value.clear();
    descriptionController.value.clear();
    totalProductController.value.clear();
    totalOrdersController.value.clear();
    priceController.value.clear();
    expireDaysController.value.clear();
    imageController.value.clear();
    imageFile.value = File('');
    imageURL.value = '';
    mimeType.value = 'image/png';
    isEditing.value = false;
    isImageUpdated.value = false;
    isSelfDelivery.value = false;
    isAdminCommissionDeduct.value = false;
    subscriptionType.value = "free";
  }
}

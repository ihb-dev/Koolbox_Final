// ignore_for_file: depend_on_referenced_packages

import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/coupon_model.dart';
import 'package:admin_panel/app/models/vendor_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RestaurantOfferController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();

  final count = 0.obs;
  RxString title = "Restaurant Offer".tr.obs;
  RxList<CouponModel> restaurantOfferList = <CouponModel>[].obs;
  Rx<TextEditingController> couponTitleController = TextEditingController().obs;
  Rx<TextEditingController> couponCodeController = TextEditingController().obs;
  Rx<TextEditingController> couponAmountController = TextEditingController().obs;
  Rx<TextEditingController> couponMinAmountController = TextEditingController().obs;
  Rx<TextEditingController> expireDateController = TextEditingController().obs;
  RxList<VendorModel> restaurantList = <VendorModel>[].obs;
  Rx<VendorModel> selectedRestaurantId = VendorModel().obs;

  DateTime selectedDate = DateTime.now();
  RxBool isEditing = false.obs;
  RxBool isLoading = true.obs;
  RxBool isActive = false.obs;
  Rx<String> editingId = "".obs;

  RxString selectedAdminCommissionType = "Fix".obs;
  List<String> adminCommissionType = ["Fix", "Percentage"];
  RxString couponPrivateType = "Public".obs;
  List<String> couponType = ["Private", "Public"];

  var currentPage = 1.obs;
  var startIndex = 1.obs;
  var endIndex = 1.obs;
  var totalPage = 1.obs;
  RxString totalItemPerPage = '0'.obs;
  RxList<CouponModel> currentPageOffers = <CouponModel>[].obs;

  @override
  void onInit() {
    totalItemPerPage.value = Constant.numOfPageIemList.first;
    getData();
    super.onInit();
  }

  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(context: context, initialDate: selectedDate, firstDate: DateTime.now(), lastDate: DateTime(2050));
    if (picked != null && picked != selectedDate) {
      selectedDate = picked;
      expireDateController.value.text = selectedDate.toString();
    }
  }

  Future<void> getData() async {
    try {
      List<CouponModel> data = await FireStoreUtils.getRestaurantOffer();
      restaurantOfferList.value = data;
      await setOfferPagination(totalItemPerPage.value);
      await FireStoreUtils.getAllRestaurant().then((value) {
        restaurantList.value = value;
      });
    } catch (e) {
      print("Restaurant Offer getData error: $e");
    }
    isLoading.value = false;
  }

  Future<void> addOffer() async {
    try {
      Constant.waitingLoader();
      await FireStoreUtils.addRestaurantOffer(
        CouponModel(
          id: Constant.getRandomString(20),
          active: isActive.value,
          minAmount: couponMinAmountController.value.text,
          title: couponTitleController.value.text,
          code: couponCodeController.value.text,
          isVendorOffer: true,
          vendorId: selectedRestaurantId.value.id,
          amount: couponAmountController.value.text,
          isFix: selectedAdminCommissionType.value == "Fix" ? true : false,
          isPrivate: couponPrivateType.value == "Public" ? false : true,
          expireAt: Timestamp.fromDate(selectedDate),
        ),
      );
      await getData();
      Get.back();
      setDefaultData();
      Get.back();
      ShowToastDialog.successToast("Restaurant Offer Added".tr);
    } catch (e) {
      Get.back();
      ShowToastDialog.errorToast("Something went wrong".tr);
    }
  }

  Future<void> updateOffer() async {
    try {
      isEditing = true.obs;
      Constant.waitingLoader();
      await FireStoreUtils.updateRestaurantOffer(CouponModel(
        id: editingId.value,
        active: isActive.value,
        isVendorOffer: true,
        minAmount: couponMinAmountController.value.text,
        title: couponTitleController.value.text,
        code: couponCodeController.value.text,
        vendorId: selectedRestaurantId.value.id,
        amount: couponAmountController.value.text,
        isFix: selectedAdminCommissionType.value == "Fix" ? true : false,
        isPrivate: couponPrivateType.value == "Public" ? false : true,
        expireAt: Timestamp.fromDate(selectedDate),
      ));
      await getData();
      isEditing = false.obs;
      Get.back();
      setDefaultData();
      Get.back();
      ShowToastDialog.successToast("Restaurant Offer Updated".tr);
    } catch (e) {
      Get.back();
      ShowToastDialog.errorToast("Something went wrong".tr);
    }
  }

  Future<void> removeOffer(CouponModel couponModel) async {
    try {
      Constant.waitingLoader();
      await FirebaseFirestore.instance.collection(CollectionName.coupon).doc(couponModel.id).delete();
      selectedRestaurantId.value = VendorModel();
      await getData();
      Get.back();
      ShowToastDialog.successToast("Restaurant Offer deleted...!".tr);
    } catch (e) {
      Get.back();
      ShowToastDialog.errorToast("Restaurant Offer went wrong".tr);
    }
  }

  void setDefaultData() {
    couponTitleController.value.text = '';
    couponCodeController.value.text = '';
    couponMinAmountController.value.text = '';
    couponAmountController.value.text = '';
    expireDateController.value.text = '';
    isActive.value = false;
    isEditing.value = false;
  }

  int pageOfferValue(String data) {
    if (data == 'All') {
      return restaurantOfferList.length;
    } else {
      return int.parse(data);
    }
  }

  Future<void> setOfferPagination(String page) async {
    totalItemPerPage.value = page;

    int itemPerPage = pageOfferValue(page);

    totalPage.value = (restaurantOfferList.length / itemPerPage).ceil();

    startIndex.value = (currentPage.value - 1) * itemPerPage;

    endIndex.value = (currentPage.value * itemPerPage) > restaurantOfferList.length ? restaurantOfferList.length : (currentPage.value * itemPerPage);

    if (endIndex.value < startIndex.value) {
      currentPage.value = 1;
      setOfferPagination(page);
    } else {
      currentPageOffers.value = restaurantOfferList.sublist(startIndex.value, endIndex.value);
    }
  }
}

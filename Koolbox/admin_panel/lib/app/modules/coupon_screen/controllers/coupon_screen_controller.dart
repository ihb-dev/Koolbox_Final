// ignore_for_file: depend_on_referenced_packages

import 'package:admin_panel/app/models/coupon_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../constant/collection_name.dart';
import '../../../constant/constants.dart';
import '../../../constant/show_toast.dart';

class CouponScreenController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();

  final count = 0.obs;
  RxString title = "Coupon".tr.obs;
  RxList<CouponModel> couponList = <CouponModel>[].obs;
  Rx<TextEditingController> couponTitleController = TextEditingController().obs;
  Rx<TextEditingController> couponCodeController = TextEditingController().obs;
  Rx<TextEditingController> couponAmountController = TextEditingController().obs;
  Rx<TextEditingController> couponMinAmountController = TextEditingController().obs;
  Rx<TextEditingController> expireDateController = TextEditingController().obs;

  DateTime selectedDate = DateTime.now();

  RxBool isEditing = false.obs;
  RxBool isLoading = true.obs;
  RxBool isActive = false.obs;
  Rx<String> editingId = "".obs;

  RxString selectedAdminCommissionType = "Fix".obs;
  List<String> adminCommissionType = ["Fix", "Percentage"];

  RxString couponPrivateTyep = "Public".obs;
  List<String> couponType = ["Private", "Public"];

  var currentPage = 1.obs;
  var startIndex = 1.obs;
  var endIndex = 1.obs;
  var totalPage = 1.obs;
  RxString totalItemPerPage = '0'.obs;
  RxList<CouponModel> currentPageCoupons = <CouponModel>[].obs;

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
      List<CouponModel> data = await FireStoreUtils.getCoupon();
      couponList.value = data;
      await setCouponPagination(totalItemPerPage.value);
    } finally {
      isLoading.value = false;
    }
    isLoading.value = false;
  }

  Future<void> addCoupon() async {
    try {
      await FireStoreUtils.addCoupon(CouponModel(
        id: Constant.getRandomString(20),
        active: isActive.value,
        isVendorOffer: false,
        minAmount: couponMinAmountController.value.text,
        title: couponTitleController.value.text,
        code: couponCodeController.value.text,
        vendorId: '',
        amount: couponAmountController.value.text,
        isFix: selectedAdminCommissionType.value == "Fix" ? true : false,
        isPrivate: couponPrivateTyep.value == "Public" ? false : true,
        expireAt: Timestamp.fromDate(selectedDate),
      ));

      await getData();
      ShowToastDialog.successToast("Coupon added successfully".tr);
    } catch (e) {
      ShowToastDialog.errorToast("Failed to add coupon".tr);
    }
  }

  Future<void> updateCoupon() async {
    try {
      isEditing = true.obs;
      await FireStoreUtils.updateCoupon(CouponModel(
        id: editingId.value,
        active: isActive.value,
        minAmount: couponMinAmountController.value.text,
        title: couponTitleController.value.text,
        code: couponCodeController.value.text,
        isVendorOffer: false,
        vendorId: '',
        amount: couponAmountController.value.text,
        isFix: selectedAdminCommissionType.value == "Fix" ? true : false,
        isPrivate: couponPrivateTyep.value == "Public" ? false : true,
        expireAt: Timestamp.fromDate(selectedDate),
      ));
      await getData();
      isEditing = false.obs;
      ShowToastDialog.successToast("Coupon updated successfully".tr);
    } catch (e) {
      ShowToastDialog.errorToast("Failed to update coupon".tr);
    }
  }

  Future<void> removeCoupon(CouponModel couponModel) async {
    try {
      Constant.waitingLoader();
      await FirebaseFirestore.instance.collection(CollectionName.coupon).doc(couponModel.id).delete();
      await getData();
      ShowToastDialog.successToast("Coupon deleted successfully!".tr);
    } catch (e) {
      ShowToastDialog.errorToast("Coupon delete failed".tr);
    } finally {
      Get.back();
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

  int pageCouponValue(String data) {
    if (data == 'All') {
      return couponList.length;
    } else {
      return int.parse(data);
    }
  }

  Future<void> setCouponPagination(String page) async {
    totalItemPerPage.value = page;

    int itemPerPage = pageCouponValue(page);

    totalPage.value = (couponList.length / itemPerPage).ceil();

    startIndex.value = (currentPage.value - 1) * itemPerPage;

    endIndex.value = (currentPage.value * itemPerPage) > couponList.length ? couponList.length : (currentPage.value * itemPerPage);

    if (endIndex.value < startIndex.value) {
      currentPage.value = 1;
      setCouponPagination(page);
    } else {
      currentPageCoupons.value = couponList.sublist(startIndex.value, endIndex.value);
    }
  }
}

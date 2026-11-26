// ignore_for_file: depend_on_referenced_packages

import 'package:admin_panel/app/modules/finance_setting/views/other_screen/currency_view.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/currency_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:nb_utils/nb_utils.dart';

class CurrencyController extends GetxController {
  RxString title = "Currency".tr.obs;

  Rx<TextEditingController> nameController = TextEditingController().obs;
  Rx<TextEditingController> codeController = TextEditingController().obs;
  Rx<TextEditingController> symbolController = TextEditingController().obs;
  Rx<TextEditingController> decimalDigitsController = TextEditingController().obs;
  Rx<bool> isActive = false.obs;
  Rx<SymbolAt> symbolAt = SymbolAt.symbolAtLeft.obs;
  RxBool isEditing = false.obs;
  RxList<CurrencyModel> currencyList = <CurrencyModel>[].obs;
  Rx<CurrencyModel> currencyModel = CurrencyModel().obs;
  RxBool isLoading = false.obs;

  var currentPage = 1.obs;
  var startIndex = 1.obs;
  var endIndex = 1.obs;
  var totalPage = 1.obs;
  RxString totalItemPerPage = '0'.obs;
  RxList<CurrencyModel> currentPageCurrency = <CurrencyModel>[].obs;

  @override
  void onInit() {
    totalItemPerPage.value = Constant.numOfPageIemList.first;
    getData();
    super.onInit();
  }

  Future<void> getData() async {
    try {
      List<CurrencyModel> data = await FireStoreUtils.getCurrencyList();
      currencyList.value = data;
      await setCurrencyPagination(totalItemPerPage.value);
    } catch (e) {
      ShowToastDialog.errorToast("Failed to load currency data".tr);
    }
  }

  void setDefaultData() {
    nameController.value.text = "";
    symbolController.value.text = "";
    decimalDigitsController.value.text = "";
    codeController.value.text = "";
    isActive = false.obs;
    symbolAt = SymbolAt.symbolAtLeft.obs;
    isEditing = false.obs;
  }

  Future<void> updateCurrency() async {
    try {
      Constant.waitingLoader();
      currencyModel.value.active = isActive.value;
      currencyModel.value.name = nameController.value.text;
      currencyModel.value.code = codeController.value.text;
      currencyModel.value.symbol = symbolController.value.text;
      currencyModel.value.decimalDigits = decimalDigitsController.value.text.toInt();
      currencyModel.value.symbolAtRight = symbolAt.value == SymbolAt.symbolAtRight;

      await FireStoreUtils.updateCurrency(currencyModel.value);
      await getData();
      ShowToastDialog.closeLoader();
      Get.back();
      ShowToastDialog.successToast("Currency updated successfully".tr);
      setDefaultData();
    } catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.errorToast("Something went wrong".tr);
    }
  }

  Future<void> addCurrency() async {
    try {
      Constant.waitingLoader();
      currencyModel.value.id = Constant.getRandomString(20);
      currencyModel.value.active = isActive.value;
      currencyModel.value.createdAt = Timestamp.now();
      currencyModel.value.name = nameController.value.text;
      currencyModel.value.code = codeController.value.text;
      currencyModel.value.symbol = symbolController.value.text;
      currencyModel.value.decimalDigits = decimalDigitsController.value.text.toInt();
      currencyModel.value.symbolAtRight = symbolAt.value == SymbolAt.symbolAtRight;

      await FireStoreUtils.addCurrency(currencyModel.value);
      await getData();
      ShowToastDialog.closeLoader();
      Get.back();
      ShowToastDialog.successToast("Currency added successfully".tr);
      setDefaultData();
    } catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.errorToast("Something went wrong".tr);
    }
  }

  Future<void> removeCurrency(CurrencyModel currencyModel) async {
    try {
      Constant.waitingLoader();
      await FirebaseFirestore.instance.collection(CollectionName.currencies).doc(currencyModel.id).delete();
      await getData();
      Get.back();
      ShowToastDialog.successToast("Currency deleted successfully".tr);
    } catch (error) {
      ShowToastDialog.errorToast("Delete failed".tr);
    } finally {
      ShowToastDialog.closeLoader();
    }
  }

  Future<void> disableAllCurrencies() async {
    for (var currency in currencyList) {
      if (currency.active!) {
        currency.active = false;
        await FireStoreUtils.updateCurrency(currency);
      }
    }
  }

  int pageCurrencyValue(String data) {
    if (data == 'All') {
      return currencyList.length;
    } else {
      return int.parse(data);
    }
  }

  Future<void> setCurrencyPagination(String page) async {
    totalItemPerPage.value = page;

    int itemPerPage = pageCurrencyValue(page);

    totalPage.value = (currencyList.length / itemPerPage).ceil();

    startIndex.value = (currentPage.value - 1) * itemPerPage;

    endIndex.value = (currentPage.value * itemPerPage) > currencyList.length ? currencyList.length : (currentPage.value * itemPerPage);

    if (endIndex.value < startIndex.value) {
      currentPage.value = 1;
      setCurrencyPagination(page);
    } else {
      currentPageCurrency.value = currencyList.sublist(startIndex.value, endIndex.value);
    }
  }
}

// ignore_for_file: depend_on_referenced_packages

import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/tax_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class TaxController extends GetxController {
  RxString title = "Taxes".tr.obs;
  RxBool isLoading = false.obs;
  RxBool isEditing = false.obs;
  RxList<TaxModel> taxList = <TaxModel>[].obs;
  Rx<TaxModel> taxModel = TaxModel().obs;
  Rx<TextEditingController> taxNameController = TextEditingController().obs;
  Rx<TextEditingController> taxAmountController = TextEditingController().obs;

  Rx<bool> isActive = true.obs;
  RxString selectedCountry = "India".obs;

  List<String> taxType = ["Percentage", "Fix"];
  RxString selectedTaxType = "Percentage".obs;

  List<String> multipleTaxType = ["Restaurant", "Delivery", "Packaging", "Product Wise"];
  RxString selectedMultipleTaxType = "Restaurant".obs;

  // Global tax calculation mode persisted in settings/globalValue.taxMode
  // as a string: "order_wise" (default) or "product_wise".
  RxString taxMode = "order_wise".obs;
  RxBool isSavingTaxMode = false.obs;

  var currentPage = 1.obs;
  var startIndex = 1.obs;
  var endIndex = 1.obs;
  var totalPage = 1.obs;
  RxString totalItemPerPage = '0'.obs;
  RxList<TaxModel> currentPageTax = <TaxModel>[].obs;


  @override
  void onInit() {
    totalItemPerPage.value = Constant.numOfPageIemList.first;
    super.onInit();
    getData();
  }

  Future<void> getData() async {
    try {
      List<TaxModel>? data = await FireStoreUtils.getTax();
      taxList.value = data;
      await setTaxPagination(totalItemPerPage.value);
      await loadTaxMode();
    } catch (e) {
      ShowToastDialog.errorToast("Failed to load tax data".tr);
    }
  }

  Future<void> loadTaxMode() async {
    try {
      final doc = await FirebaseFirestore.instance.collection(CollectionName.settings).doc("globalValue").get();
      if (doc.exists && doc.data() != null) {
        final mode = (doc.data()!['taxMode'] ?? 'order_wise').toString();
        if (mode == 'product_wise' || mode == 'order_wise') {
          taxMode.value = mode;
        }
      }
    } catch (_) {
      // Silent fallback to default "order_wise".
    }
  }

  Future<void> saveTaxMode(String mode) async {
    if (mode != 'order_wise' && mode != 'product_wise') return;
    if (taxMode.value == mode) return;
    try {
      isSavingTaxMode.value = true;
      await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("globalValue")
          .set({'taxMode': mode}, SetOptions(merge: true));
      taxMode.value = mode;
      ShowToastDialog.successToast("Tax mode updated.".tr);
    } catch (e) {
      ShowToastDialog.errorToast("Failed to update tax mode.".tr);
    } finally {
      isSavingTaxMode.value = false;
    }
  }

  void setDefaultData() {
    selectedCountry.value = "India";
    selectedTaxType.value = "Fix";
    selectedMultipleTaxType.value = "Restaurant";
    taxNameController.value.text = "";
    taxAmountController.value.text = "";
    isEditing.value = false;
  }

  Future<void> addTax() async {
    try {
      Constant.waitingLoader();
      taxModel.value.id = Constant.getRandomString(20);
      taxModel.value.active = isActive.value;
      taxModel.value.country = selectedCountry.value;
      taxModel.value.isFix = selectedTaxType.value == "Fix";
      taxModel.value.name = taxNameController.value.text;
      taxModel.value.value = taxAmountController.value.text;
      taxModel.value.type = multipleTaxxType(selectedMultipleTaxType.value);

      await FireStoreUtils.addTax(taxModel.value);
      await getData();
      Get.back();
      ShowToastDialog.successToast("Tax added successfully.".tr);
    } catch (e) {
      ShowToastDialog.errorToast("Failed to add tax.".tr);
    } finally {
      ShowToastDialog.closeLoader();
    }
  }

  String multipleTaxxType(String type) {
    switch (type) {
      case "Restaurant":
        return "restaurant";
      case "Delivery":
        return "delivery";
      case "Packaging":
        return "packaging";
      case "Product Wise":
        return "product_wise";
      default:
        return "packaging";
    }
  }

  Future<void> updateTax() async {
    try {
      Constant.waitingLoader();

      taxModel.value.active = isActive.value;
      taxModel.value.country = selectedCountry.value;
      taxModel.value.isFix = selectedTaxType.value == "Fix";
      taxModel.value.name = taxNameController.value.text;
      taxModel.value.value = taxAmountController.value.text;
      taxModel.value.type = multipleTaxxType(selectedMultipleTaxType.value);

      await FireStoreUtils.updateTax(taxModel.value);
      await getData();
      Get.back();
      ShowToastDialog.successToast("Tax updated successfully.".tr);
    } catch (e) {
      ShowToastDialog.errorToast("Failed to update tax.".tr);
    } finally {
      ShowToastDialog.closeLoader();
    }
  }

  Future<void> removeTax(TaxModel taxModel) async {
    try {
      Constant.waitingLoader();
      await FirebaseFirestore.instance.collection(CollectionName.countryTax).doc(taxModel.id).delete();
      await getData();
      Get.back();
      ShowToastDialog.successToast("Tax removed successfully.".tr);
    } catch (e) {
      ShowToastDialog.errorToast("Tax delete failed.".tr);
    } finally {
      ShowToastDialog.closeLoader();
    }
  }

  String displayTaxType(String type) {
    switch (type) {
      case "restaurant":
        return "Restaurant";
      case "delivery":
        return "Delivery";
      case "packaging":
        return "Packaging";
      case "product_wise":
        return "Product Wise";
      default:
        return "-";
    }
  }

  int pageTaxValue(String data) {
    if (data == 'All') {
      return taxList.length;
    } else {
      return int.parse(data);
    }
  }

  Future<void> setTaxPagination(String page) async {
    totalItemPerPage.value = page;

    int itemPerPage = pageTaxValue(page);

    totalPage.value = (taxList.length / itemPerPage).ceil();

    startIndex.value = (currentPage.value - 1) * itemPerPage;

    endIndex.value = (currentPage.value * itemPerPage) > taxList.length ? taxList.length : (currentPage.value * itemPerPage);

    if (endIndex.value < startIndex.value) {
      currentPage.value = 1;
      setTaxPagination(page);
    } else {
      currentPageTax.value = taxList.sublist(startIndex.value, endIndex.value);
    }
  }
}

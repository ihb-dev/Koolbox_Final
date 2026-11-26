// ignore_for_file: depend_on_referenced_packages

import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ItemTagsController extends GetxController {
  RxString title = "Item Tags".tr.obs;
  RxBool isLoading = false.obs;
  RxBool isEditing = false.obs;
  RxString editingValue = "".obs;

  RxList<String> itemTagList = <String>[].obs;
  Rx<TextEditingController> itemTagController = TextEditingController().obs;

  @override
  void onInit() {
    isLoading.value = true;
    getData();
    isLoading.value = false;
    super.onInit();
  }

  Future<void> getData() async {
    itemTagList.value = await FireStoreUtils.getItemTags();
  }

  void setDefaultData() {
    itemTagController.value.text = "";
    editingValue.value = "";
    isEditing.value = false;
    isLoading.value = false;
  }

  Future<void> addItemTag() async {
    itemTagList.add(itemTagController.value.text);
    await FireStoreUtils.addItemTags(itemTagList);
    setDefaultData();
  }

  Future<void> updateItemTag() async {
    isEditing.value = true;
    itemTagList[itemTagList.indexWhere((element) => element == editingValue.value)] = itemTagController.value.text;
    await FireStoreUtils.addItemTags(itemTagList);
    setDefaultData();
    isEditing.value = false;
  }

  Future<void> removeItemTag(String reason) async {
    itemTagList.remove(reason);
    await FirebaseFirestore.instance.collection(CollectionName.settings).doc("item_tags").set(<String, List<String>>{"tags": itemTagList}).then((value) {
      ShowToastDialog.successToast("Item Tag Deleted...!".tr);
    }).catchError((error) {
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    });
    setDefaultData();
  }
}

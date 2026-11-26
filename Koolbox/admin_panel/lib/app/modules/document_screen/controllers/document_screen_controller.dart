// ignore_for_file: depend_on_referenced_packages

import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/documents_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../views/document_screen_view.dart';

class DocumentScreenController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();
  RxString title = "Document".tr.obs;

  Rx<TextEditingController> documentNameController = TextEditingController().obs;
  Rx<SideAt> documentSide = SideAt.isOneSide.obs;
  RxBool isEditing = false.obs;
  RxBool isLoading = true.obs;
  RxBool isActive = true.obs;
  Rx<String> editingId = "".obs;
  RxList<DocumentsModel> documentsList = <DocumentsModel>[].obs;
  List<String> documentType = ["Driver", "Vendor"];
  RxString selectedDocumentType = "Driver".obs;

  var currentPage = 1.obs;
  var startIndex = 1.obs;
  var endIndex = 1.obs;
  var totalPage = 1.obs;
  RxString totalItemPerPage = '0'.obs;
  RxList<DocumentsModel> currentPageDocuments = <DocumentsModel>[].obs;

  @override
  Future<void> onInit() async {
    totalItemPerPage.value = Constant.numOfPageIemList.first;
    await getData();
    super.onInit();
  }

  Future<void> getData() async {
    List<DocumentsModel> data = await FireStoreUtils.getDocument();
    documentsList.value = data;
    await setDocumentPagination(totalItemPerPage.value);
    isLoading.value = false;
  }

  void setDefaultData() {
    documentNameController.value.text = "";
    editingId.value = "";
    documentSide = SideAt.isOneSide.obs;
    selectedDocumentType.value = "Driver";
    isActive.value = true;
    isEditing.value = false;
  }

  Future<void> updateDocument() async {
    Constant.waitingLoader();
    try {
      isEditing = true.obs;
      await FireStoreUtils.updateDocument(DocumentsModel(
          id: editingId.value,
          active: isActive.value,
          isTwoSide: documentSide.value == SideAt.isTwoSide ? true : false,
          title: documentNameController.value.text,
          type: selectedDocumentType.value));
      await getData();
      ShowToastDialog.successToast("Document updated successfully!".tr);
    } catch (e) {
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    } finally {
      isEditing.value = false;
      Get.back();
    }
  }

  Future<void> addDocument() async {
    try {
      Constant.waitingLoader();
      await FireStoreUtils.addDocument(DocumentsModel(
          id: Constant.getRandomString(20),
          active: isActive.value,
          isTwoSide: documentSide.value == SideAt.isTwoSide ? true : false,
          title: documentNameController.value.text,
          type: selectedDocumentType.value));
      ShowToastDialog.successToast("Document added successfully!".tr);
    } catch (e) {
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    } finally {
      Get.back(); // close loader
    }
  }

  Future<void> removeDocument(DocumentsModel documentsModel) async {
    try {
      Constant.waitingLoader();
      await FirebaseFirestore.instance.collection(CollectionName.documents).doc(documentsModel.id).delete();
      await getData();
      ShowToastDialog.successToast("Document deleted successfully!".tr);
    } catch (e) {
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    } finally {
      Get.back();
    }
  }

  int pageDocumentValue(String data) {
    if (data == 'All') {
      return documentsList.length;
    } else {
      return int.parse(data);
    }
  }

  Future<void> setDocumentPagination(String page) async {
    totalItemPerPage.value = page;

    int itemPerPage = pageDocumentValue(page);

    totalPage.value = (documentsList.length / itemPerPage).ceil();

    startIndex.value = (currentPage.value - 1) * itemPerPage;

    endIndex.value = (currentPage.value * itemPerPage) > documentsList.length ? documentsList.length : (currentPage.value * itemPerPage);

    if (endIndex.value < startIndex.value) {
      currentPage.value = 1;
      setDocumentPagination(page);
    } else {
      currentPageDocuments.value = documentsList.sublist(startIndex.value, endIndex.value);
    }
  }
}

// ignore_for_file: depend_on_referenced_packages

import 'dart:io';

import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:image_picker/image_picker.dart';
import 'package:nb_utils/nb_utils.dart';

import '../../../models/location_lat_lng.dart';
import '../../../models/owner_model.dart';
import '../../../pdf_generate/generate_pdf_owner.dart';

class OwnerController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();
  RxString title = "Owner".tr.obs;
  RxBool isLoading = true.obs;
  RxBool isEditing = false.obs;
  Rx<OwnerModel> ownerModel = OwnerModel().obs;

  RxList<OwnerModel> currentPageOwnerList = <OwnerModel>[].obs;
  Rx<TextEditingController> searchController = TextEditingController().obs;
  Rx<TextEditingController> imageController = TextEditingController().obs;
  Rx<TextEditingController> firstNameController = TextEditingController().obs;
  Rx<TextEditingController> lastNameController = TextEditingController().obs;
  Rx<TextEditingController> emailController = TextEditingController().obs;
  Rx<TextEditingController> passwordController = TextEditingController().obs;
  Rx<String?> countryCode = Constant.countryCode.obs;
  Rx<TextEditingController> phoneNumberController = TextEditingController().obs;
  Rx<TextEditingController> addressController = TextEditingController().obs;
  // selectedSearchType is the *label* shown in the dropdown ("Name",
  // "Phone", "Email"); selectedSearchTypeForData is the matching
  // Firestore column getOwner / countSearchOwner expects ("slug",
  // "phoneNumber", "email"). Bug-fix: this used to default to "Name",
  // which doesn't match any branch in getOwner — meaning a search the
  // user typed before touching the dropdown silently fell through to
  // the no-filter path.
  RxString selectedSearchTypeForData = "slug".obs;
  RxString selectedSearchType = "Name".obs;
  List<String> searchType = [
    "Name",
    "Phone",
    "Email",
  ];

  Rx<File> imagePath = File('').obs;
  RxString imageURL = "".obs;
  RxString mimeType = 'image/png'.obs;
  Rx<Uint8List> imagePickedFileBytes = Uint8List(0).obs;
  RxBool uploading = false.obs;
  RxString editingId = ''.obs;

  RxString totalItemPerPage = '0'.obs;
  var currentPage = 1.obs;
  var startIndex = 1.obs;
  var endIndex = 1.obs;
  var totalPage = 1.obs;
  RxString selectedDateOption = "All".obs;
  DateTime? startDate;
  DateTime? endDate;
  List<String> dateOption = ["All", "Last Month", "Last 6 Months", "Last Year", "Custom"];
  RxBool isSearchEnable = true.obs;
  Rx<TextEditingController> dateRangeController = TextEditingController().obs;
  RxString selectedDateOptionForPdf = "All".obs;
  Rx<DateTimeRange> selectedDateRangeForPdf =
      (DateTimeRange(start: DateTime(DateTime.now().year, DateTime.january, 1), end: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 23, 59, 0, 0))).obs;
  RxBool isCustomVisible = false.obs;
  DateTime? startDateForPdf;
  DateTime? endDateForPdf;
  RxBool isHistoryDownload = false.obs;
  RxBool isPasswordVisible = true.obs;

  Rx<LocationLatLng> locationLatLng = LocationLatLng().obs;

  Rx<DateTimeRange> selectedDateRange = (DateTimeRange(
    start: DateTime(
      DateTime.now().year,
      DateTime.now().month - 5,
      1,
    ),
    end: DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
      23,
      59,
      59,
      999,
    ),
  )).obs;

  @override
  void onInit() {
    getOwner();

    super.onInit();
  }

  Future<void> getOwner() async {
    totalItemPerPage.value = Constant.numOfPageIemList.first;
    await FireStoreUtils.countOwners();
    await setPagination(totalItemPerPage.value);
    isLoading.value = false;
  }

  void getArgument(OwnerModel ownerModels) {
    ownerModel.value = ownerModels;
    isEditing.value = true;

    imagePath.value = File("");
    firstNameController.value.text = ownerModel.value.firstName!;
    lastNameController.value.text = ownerModel.value.lastName!;
    emailController.value.text = ownerModel.value.email!;
    countryCode.value = ownerModel.value.countryCode!;
    phoneNumberController.value.text = ownerModel.value.phoneNumber!;
    if (ownerModel.value.profileImage != null && ownerModel.value.profileImage!.isNotEmpty) {
      imageController.value.text = ownerModel.value.profileImage!;
      imageURL.value = ownerModel.value.profileImage!;
    }
    editingId.value = ownerModel.value.id!;
  }

  int pageValue(String data) {
    if (data == 'All') {
      return Constant.ownerLength!;
    } else {
      return int.parse(data);
    }
  }

  Future<void> setPagination(String page) async {
    totalItemPerPage.value = page;
    int itemPerPage = pageValue(page);
    totalPage.value = (Constant.ownerLength! / itemPerPage).ceil();
    startIndex.value = (currentPage.value - 1) * itemPerPage;
    endIndex.value = (currentPage.value * itemPerPage) > Constant.ownerLength! ? Constant.ownerLength! : (currentPage.value * itemPerPage);
    if (endIndex.value < startIndex.value) {
      currentPage.value = 1;
      setPagination(page);
    } else {
      try {
        // Bug-fix: the search query used to be slugified
        // (`text.toSlug(delimiter: '-')`) before being passed in, which
        // turned "John Smith" into "john-smith". The keyword arrays in
        // Firestore are stored as plain lowercased prefixes / words, so
        // the `arrayContains` lookup never matched. `getOwner` already
        // handles the trim + lowercase internally — pass the raw text.
        List<OwnerModel> currentPageOwner = await FireStoreUtils.getOwner(
          currentPage.value,
          itemPerPage,
          searchController.value.text,
          selectedSearchTypeForData.value,
          selectedDateRange.value,
        );
        currentPageOwnerList.value = currentPageOwner;
      } catch (error) {
        if (kDebugMode) {}
      }
    }
    update();
  }

  /// Run a name / phone / email search.
  ///
  /// Counts the matching rows (so the pagination header is correct),
  /// resets to page 1, then loads the first page. Idempotent — calling
  /// it twice in a row with the same query just refreshes.
  Future<void> performSearch() async {
    // Keep `selectedSearchTypeForData` in sync with the dropdown label
    // so a user who types a query without first changing the dropdown
    // still hits the correct Firestore column.
    await getSearchType();
    currentPage.value = 1;
    await FireStoreUtils.countSearchOwner(
      searchController.value.text,
      selectedSearchTypeForData.value,
    );
    await setPagination(totalItemPerPage.value);
    isSearchEnable.value = false;
  }

  /// Clear an active search and re-load the unfiltered first page.
  Future<void> clearSearch() async {
    searchController.value.text = "";
    currentPage.value = 1;
    isSearchEnable.value = true;
    await getOwner();
  }

  List<OwnerModel> ownerList = [];

  Future<void> downloadOrdersPdf(BuildContext context) async {
    isHistoryDownload(true);
    ownerList = await FireStoreUtils.dataForOwnerPdf(selectedDateRangeForPdf.value);
    await generateOwnerExcelWeb(ownerList, selectedDateRangeForPdf.value);
    if (context.mounted) {
      Navigator.pop(context);
    }
    isHistoryDownload(false);
  }

  Future<void> getSearchType() async {
    if (selectedSearchType.value == "Phone") {
      selectedSearchTypeForData.value = "phoneNumber";
    } else if (selectedSearchType.value == "Email") {
      selectedSearchTypeForData.value = "email";
    } else {
      selectedSearchTypeForData.value = "slug";
    }
  }

  Future<void> removeOwners(OwnerModel ownerModel) async {
    try {
      Constant.waitingLoader();
      await FirebaseFirestore.instance.collection(CollectionName.owner).doc(ownerModel.id).delete();
      QuerySnapshot vendorSnapshot = await FirebaseFirestore.instance.collection(CollectionName.vendors).where("ownerId", isEqualTo: ownerModel.id).get();
      for (var vendorDoc in vendorSnapshot.docs) {
        String vendorId = vendorDoc.id;
        QuerySnapshot productSnapshot = await FirebaseFirestore.instance.collection(CollectionName.product).where("vendorId", isEqualTo: vendorId).get();
        for (var productDoc in productSnapshot.docs) {
          await productDoc.reference.delete();
        }
        await vendorDoc.reference.delete();
      }
      Get.back();
      ShowToastDialog.successToast("Owner deleted successfully!");
      getOwner();
    } catch (e) {
      Get.back();
      ShowToastDialog.errorToast("Error deleting owner data. Try again!");
    }
  }

  Future<void> updateOwner() async {
    Constant.waitingLoader();
    if (imagePath.value.path.isNotEmpty) {
      String? downloadUrl = await FireStoreUtils.uploadPic(PickedFile(imagePath.value.path), "profileImage".tr, editingId.value, mimeType.value);
      ownerModel.value.profileImage = downloadUrl;
    }
    ownerModel.value.id = editingId.value;
    ownerModel.value.firstName = firstNameController.value.text;
    ownerModel.value.lastName = lastNameController.value.text;
    ownerModel.value.slug = ownerModel.value.fullNameString().toSlug(delimiter: '-');
    ownerModel.value.searchNameKeywords = Constant.generateKeywords(ownerModel.value.fullNameString());

    bool isSaved = await FireStoreUtils.updateOwner(ownerModel.value);
    if (isSaved) {
      Get.back();
      getOwner();
      ShowToastDialog.successToast("Owner data updated".tr);
    } else {
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
      Get.back();
    }
  }

  Future<UserCredential?> signUpEmailWithPass() async {
    try {
      FirebaseApp secondaryApp = await Firebase.initializeApp(
        name: "SecondaryApp",
        options: Firebase.app().options,
      );
      return await FirebaseAuth.instanceFor(app: secondaryApp).createUserWithEmailAndPassword(
        email: emailController.value.text.toString(),
        password: passwordController.value.text,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        log('The password provided is too weak.');
      } else if (e.code == 'email-already-in-use') {
        ShowToastDialog.closeLoader();
        log('The account already exists for that email.');
      }
    }
    return null;
  }

  Future<void> addOwner() async {
    try {
      Constant.waitingLoader();
      await signUpEmailWithPass().then((value) async {
        ownerModel.value.id = value!.user!.uid;
        ownerModel.value.firstName = firstNameController.value.text;
        ownerModel.value.lastName = lastNameController.value.text;
        if (imagePath.value.path.isNotEmpty && imagePath.value.path != "") {
          String? downloadUrl = await FireStoreUtils.uploadPic(PickedFile(imagePath.value.path), "profileImage/${ownerModel.value.id}", "${ownerModel.value.id}", mimeType.value);
          ownerModel.value.profileImage = downloadUrl;
        }
        ownerModel.value.countryCode = countryCode.value;
        ownerModel.value.phoneNumber = phoneNumberController.value.text;
        ownerModel.value.email = emailController.value.text;
        ownerModel.value.password = passwordController.value.text;
        ownerModel.value.loginType = Constant.emailLoginType;
        ownerModel.value.slug = ownerModel.value.fullNameString().toSlug(delimiter: '-');
        ownerModel.value.walletAmount = '0.0';
        ownerModel.value.isVerified = true;
        ownerModel.value.active = true;
        ownerModel.value.userType = Constant.owner;
        ownerModel.value.createdAt = Timestamp.now();
        ownerModel.value.searchEmailKeywords = Constant.generateKeywords(emailController.value.text);
        ownerModel.value.searchNameKeywords = Constant.generateKeywords(ownerModel.value.fullNameString());

        await FireStoreUtils.addOwner(ownerModel.value);
        Get.back();
        await setPagination(totalItemPerPage.value);
        ShowToastDialog.successToast("Owner Added..".tr);
        setDefaultData();
      });
    } catch (e) {
      Get.back();
      ShowToastDialog.errorToast("Something went wrong!".tr);
    }
  }

  void setDefaultData() {
    firstNameController.value.text = '';
    lastNameController.value.text = '';
    countryCode.value = Constant.countryCode;
    phoneNumberController.value.text = '';
    emailController.value.text = '';
    passwordController.value.text = '';
    imageController.value.text = "";
    imagePath.value = File('');
    mimeType.value = 'image/png';
    editingId.value = '';
    isEditing.value = false;
  }

  String getVendorVerificationStatus(OwnerModel vendor) {
    final docs = vendor.verifyDocument ?? [];

    // Document not uploaded
    if ((vendor.isVerified ?? false) == false && docs.isEmpty) {
      return "Document Not Uploaded";
    }

    // Pending (if any doc is pending)
    final hasPending = docs.any((doc) => doc.status == "pending");
    if (hasPending) {
      return "Pending Verification";
    }

    // Verified
    if ((vendor.isVerified ?? false) == true) {
      if (docs.isEmpty) {
        return "Verified";
      }

      final allApproved = docs.every((doc) => doc.status == "approved");

      if (allApproved) {
        return "Verified";
      }
    }

    // Not verified
    return "Not Verified";
  }

  Color getVendorVerificationColor(OwnerModel owner) {
    final status = getVendorVerificationStatus(owner);

    switch (status) {
      case "Verified":
        return AppThemeData.green400;
      case "Pending Verification":
        return AppThemeData.blue400;
      case "Document Not Uploaded":
        return AppThemeData.danger300;
      default:
        return AppThemeData.red400;
    }
  }
}

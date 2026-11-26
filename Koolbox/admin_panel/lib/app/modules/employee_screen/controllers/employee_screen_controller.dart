import 'dart:io';
import 'dart:typed_data';

import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/employee_model.dart';
import 'package:admin_panel/app/models/role_permission_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/app/utils/notification_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;

class EmployeeScreenController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();

  RxString title = "Employees".tr.obs;

  RxBool isLoading = true.obs;
  RxBool isEditing = false.obs;
  RxBool isSearchEnable = true.obs;
  RxString editingId = ''.obs;

  RxBool isPasswordVisible = true.obs;
  RxBool isConfirmPasswordVisible = true.obs;
  Rx<String> countryCode = '+91'.obs;
  Rx<TextEditingController> firstNameController = TextEditingController().obs;
  Rx<TextEditingController> lastNameController = TextEditingController().obs;
  Rx<TextEditingController> emailController = TextEditingController().obs;
  Rx<TextEditingController> passwordController = TextEditingController().obs;
  Rx<TextEditingController> confirmPasswordController = TextEditingController().obs;
  Rx<TextEditingController> phoneNumberController = TextEditingController().obs;
  Rx<TextEditingController> imageController = TextEditingController().obs;
  Rx<File> imagePath = File('').obs;
  RxString imageURL = "".obs;
  RxString mimeType = 'image/png'.obs;
  Rx<Uint8List> imagePickedFileBytes = Uint8List(0).obs;
  RxBool uploading = false.obs;

  Rx<RolePermissionModel> selectedRole = RolePermissionModel().obs;
  RxList<RolePermissionModel> roleList = <RolePermissionModel>[].obs;

  Rx<EmployeeModel> employeeModel = EmployeeModel().obs;
  RxList<EmployeeModel> currentPageUser = <EmployeeModel>[].obs;

  var currentPage = 1.obs;
  var startIndex = 1.obs;
  var endIndex = 1.obs;
  var totalPage = 1.obs;
  RxString totalItemPerPage = '0'.obs;

  Rx<TextEditingController> dateFiledController = TextEditingController().obs;

  RxString selectedDateOption = "All".obs;
  List<String> dateOption = ["All", "Last Month", "Last 6 Months", "Last Year", "Custom"];

  Rx<TextEditingController> searchController = TextEditingController().obs;
  RxString selectedSearchType = "Name".obs;
  RxString selectedSearchTypeForData = "slug".obs;
  List<String> searchType = ["Name", "Phone", "Email"];

  Rx<TextEditingController> dateRangeController = TextEditingController().obs;
  DateTime? startDateForPdf;
  DateTime? endDateForPdf;
  Rx<DateTimeRange> selectedDateRangeForPdf =
      (DateTimeRange(start: DateTime(DateTime.now().year, DateTime.january, 1), end: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 23, 59, 0, 0))).obs;

  DateTime? startDate;
  DateTime? endDate;
  Rx<DateTimeRange> selectedDateRange = (DateTimeRange(
          start: DateTime(DateTime.now().year, DateTime.now().month - 5, 1), end: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 23, 59, 59, 999)))
      .obs;

  Rx<DateTimeRange> selectedDate = DateTimeRange(
          start: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 0, 0, 0),
          end: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 23, 59, 0))
      .obs;

  @override
  void onInit() {
    getData();
    super.onInit();
  }

  Future<void> getData() async {
    totalItemPerPage.value = Constant.numOfPageIemList.first;
    isLoading.value = true;
    await getRole();
    await getEmployee();
    dateFiledController.value.text = "${DateFormat('yyyy-MM-dd').format(selectedDate.value.start)} to ${DateFormat('yyyy-MM-dd').format(selectedDate.value.end)}";
    isLoading.value = false;
  }

  void getArgument(EmployeeModel employee) {
    employeeModel.value = employee;
    isEditing.value = true;
    imagePath.value = File("");
    editingId.value = employee.id!;
    firstNameController.value.text = employee.firstName!;
    lastNameController.value.text = employee.lastName!;
    emailController.value.text = employee.email!;
    countryCode.value = employee.countryCode!;
    phoneNumberController.value.text = employee.phoneNumber!;
    employeeModel.value.isOnline = employee.isOnline;
    employeeModel.value.isActive = employee.isActive;
    employeeModel.value.createdAt = employee.createdAt;
    employeeModel.value.loginType = employee.loginType;
    employeeModel.value.fcmToken = employee.fcmToken ?? "";
    if (employee.roleId != null && roleList.isNotEmpty) {
      selectedRole.value = roleList.firstWhere(
        (role) => role.id == employee.roleId,
        orElse: () => RolePermissionModel(),
      );
    }
    if (employee.profilePic != null && employee.profilePic!.isNotEmpty) {
      imageController.value.text = employee.profilePic!;
      imageURL.value = employee.profilePic!;
    }
  }

  Future<void> getRole() async {
    await FireStoreUtils.getRole().then((value) {
      roleList.value = value;
    });
  }

  Future<void> getEmployee() async {
    await FireStoreUtils.countEmployees();
    await setPagination(totalItemPerPage.value);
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
        ShowToastDialog.errorToast("The password provided is too weak.".tr);
      } else if (e.code == 'email-already-in-use') {
        ShowToastDialog.closeLoader();
        log('The account already exists for that email.');
        ShowToastDialog.errorToast("The account already exists for that email.".tr);
      }
    }
    return null;
  }

  Future<void> addEmployee() async {
    try {
      Constant.waitingLoader();
      String? token = await NotificationService.getToken();
      await signUpEmailWithPass().then((value) async {
        EmployeeModel employee = EmployeeModel();
        employee.id = value!.user!.uid;
        employee.fcmToken = token;
        employee.firstName = firstNameController.value.text;
        employee.lastName = lastNameController.value.text;
        if (imagePath.value.path.isNotEmpty && imagePath.value.path != "") {
          String? downloadUrl = await FireStoreUtils.uploadPic(PickedFile(imagePath.value.path), "employee_profile_image/${employee.id}", "${employee.id}", mimeType.value);
          employee.profilePic = downloadUrl;
        }
        employee.countryCode = countryCode.value;
        employee.phoneNumber = phoneNumberController.value.text;
        employee.email = emailController.value.text;
        employee.password = passwordController.value.text;
        employee.loginType = Constant.emailLoginType;
        employee.slug = employee.fullNameString().toSlug(delimiter: '-');
        employee.isActive = true;
        employee.isOnline = true;
        employee.createdAt = Timestamp.now();
        employee.searchEmailKeywords = Constant.generateKeywords(emailController.value.text);
        employee.searchNameKeywords = Constant.generateKeywords(employee.fullNameString());
        employee.roleId = selectedRole.value.id;

        await FireStoreUtils.addEmployee(employee);
        Get.back();
        getEmployee();
        ShowToastDialog.successToast("Employee Added..".tr);
      });
    } catch (e) {
      Get.back();
      ShowToastDialog.errorToast("Something went wrong. Please try again.".tr);
    }
  }

  Future<void> updateEmployee() async {
    Constant.waitingLoader();
    if (imagePath.value.path.isNotEmpty) {
      String? downloadUrl = await FireStoreUtils.uploadPic(PickedFile(imagePath.value.path), "employee_profile_image/${editingId.value}", editingId.value, mimeType.value);
      employeeModel.value.profilePic = downloadUrl;
    }
    employeeModel.value.id = editingId.value;
    employeeModel.value.firstName = firstNameController.value.text.trim();
    employeeModel.value.lastName = lastNameController.value.text.trim();
    employeeModel.value.email = emailController.value.text.trim();
    employeeModel.value.countryCode = countryCode.value;
    employeeModel.value.phoneNumber = phoneNumberController.value.text.trim();
    employeeModel.value.roleId = selectedRole.value.id;
    employeeModel.value.slug = employeeModel.value.fullNameString().toSlug(delimiter: '-');
    employeeModel.value.searchNameKeywords = Constant.generateKeywords(employeeModel.value.fullNameString());
    employeeModel.value.searchEmailKeywords = Constant.generateKeywords(employeeModel.value.email.toString());
    bool isSaved = await FireStoreUtils.updateEmployee(employeeModel.value);
    if (isSaved) {
      Get.back();
      getEmployee();
      ShowToastDialog.successToast("Employee data updated".tr);
    } else {
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
      Get.back();
    }
  }

  Future<void> setPagination(String page) async {
    totalItemPerPage.value = page;
    int itemPerPage = pageValue(page);
    totalPage.value = (Constant.employeesLength! / itemPerPage).ceil();
    startIndex.value = (currentPage.value - 1) * itemPerPage;
    endIndex.value = (currentPage.value * itemPerPage) > Constant.employeesLength! ? Constant.employeesLength! : (currentPage.value * itemPerPage);
    if (endIndex.value < startIndex.value) {
      currentPage.value = 1;
      setPagination(page);
    } else {
      try {
        List<EmployeeModel> currentPageUserData = await FireStoreUtils.getEmployees(
            currentPage.value, itemPerPage, searchController.value.text.toSlug(delimiter: "-"), selectedSearchTypeForData.value, selectedDateRange.value);
        currentPageUser.value = currentPageUserData;
      } catch (error) {
        log(error.toString());
      }
    }
    update();
  }

  int pageValue(String data) {
    if (data == 'All') {
      return Constant.employeesLength!;
    } else {
      return int.parse(data);
    }
  }

  String getRoleName(String? roleId) {
    if (roleId == null || roleId.isEmpty) return "N/A";

    final role = roleList.firstWhere((element) => element.id == roleId, orElse: () => RolePermissionModel(roleTitle: "Unknown Role"));

    return role.roleTitle ?? "Unknown Role";
  }

  Future<void> removeEmployee(EmployeeModel employee) async {
    try {
      Constant.waitingLoader();
      await FirebaseFirestore.instance.collection(CollectionName.admin).doc(employee.id).delete();
      Get.back();
      ShowToastDialog.successToast("${employee.fullNameString()} deleted.".tr);
      getEmployee();
    } catch (e) {
      Get.back();
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    }
  }

  void setDefaultData() {
    firstNameController.value.text = '';
    lastNameController.value.text = '';
    countryCode.value = '+213';
    phoneNumberController.value.text = '';
    emailController.value.text = '';
    passwordController.value.text = '';
    imageController.value.text = "";
    imagePath.value = File('');
    mimeType.value = 'image/png';
    editingId.value = '';
    isEditing.value = false;
    selectedRole.value = RolePermissionModel();
  }
}

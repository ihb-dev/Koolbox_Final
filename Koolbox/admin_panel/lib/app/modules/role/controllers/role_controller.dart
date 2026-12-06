import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/role_permission_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;

class RoleController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();

  RxBool isLoading = true.obs;
  RxString title = "All Role".tr.obs;
  RxBool isEditing = false.obs;
  RxString editingValue = "".obs;
  Rx<RolePermissionModel?> selectedRole = Rx<RolePermissionModel?>(null);
  RxList<RolePermissionModel> roleList = <RolePermissionModel>[].obs;
  Rx<TextEditingController> roleNameController = TextEditingController().obs;

  RxList<String> pages = [
    "Dashboard",
    "Customer",
    "Delivery Boy",
    "Verify Delivery Boy",
    "Owner",
    "Restaurant",
    "New Restaurant Join Request",
    "Orders",
    "Category / Sub-Category",
    "Cuisines",
    "Items",
    "Admin Products",
    "Roles",
    "Employees",
    "Subscription Plans",
    "Subscription History",
    "Zones",
    "OnBoarding Screen",
    "Payout Request",
    "Banner",
    "Restaurant Offers",
    "Coupons",
    "Documents",
    "Push Notifications",
    "Email Templates",
    "Help & Support",
  ].obs;
  var permissionMap = <String, PermissionModel>{}.obs;

  // Role Pagination
  var currentPage = 1.obs;
  var startIndex = 1.obs;
  var endIndex = 1.obs;
  var totalPage = 1.obs;
  RxString totalItemPerPage = '0'.obs;
  RxList<RolePermissionModel> currentPageRoles = <RolePermissionModel>[].obs;

  @override
  void onInit() {
    getData();
    super.onInit();
  }

  Future<void> getData() async {
    totalItemPerPage.value = Constant.numOfPageIemList.first;
    resetToDefault();
    await FireStoreUtils.fireStore.collection(CollectionName.rolePermissions).get().then((value) {
      roleList.clear();
      for (var doc in value.docs) {
        roleList.add(RolePermissionModel.fromJson(doc.data()));
      }
    });
    await setRolePagination(totalItemPerPage.value);
    isLoading.value = false;
  }

  void setDefaultData() {
    roleNameController.value.text = "";
    editingValue.value = "";
    isEditing.value = false;
    title.value = "Role Settings".tr;
  }

  Future<void> addRole() async {
    try {
      String id = Constant.getUuid();

      RolePermissionModel model = RolePermissionModel(
        id: id,
        roleTitle: roleNameController.value.text.trim(),
        permissions: _defaultPermissions(),
      );

      await FireStoreUtils.addRole(model);
      ShowToastDialog.successToast("Role added".tr);
    } finally {
      clearForm();
      getData();
    }
  }

  Future<void> updateRole() async {
    if (selectedRole.value == null || selectedRole.value!.id == Constant.adminRoleId) {
      ShowToastDialog.errorToast("The root administrator role cannot be modified".tr);
      return;
    }

    selectedRole.value!.roleTitle = roleNameController.value.text.trim();

    await FireStoreUtils.addRole(selectedRole.value!);

    ShowToastDialog.successToast("Role updated".tr);
    clearForm();
    getData();
  }

  List<PermissionModel> _defaultPermissions() {
    return pages
        .map((e) => PermissionModel(
              title: e,
              isCreate: false,
              isUpdate: false,
              isDelete: false,
              isView: false,
            ))
        .toList();
  }

  void clearForm() {
    roleNameController.value.clear();
    selectedRole.value = null;
    isEditing(false);
  }

  void resetToDefault() {
    for (var page in pages) {
      permissionMap[page] = PermissionModel(
        title: page,
        isCreate: false,
        isUpdate: false,
        isDelete: false,
        isView: false,
      );
    }
  }

  bool isAdminRole(String roleName) {
    return roleName.toLowerCase() == "admin";
  }

  void loadExistingPermissions(RolePermissionModel role) {
    selectedRole.value = role;
    permissionMap.clear();
    for (var page in pages) {
      permissionMap[page] = PermissionModel(
        title: page,
        isCreate: false,
        isUpdate: false,
        isDelete: false,
        isView: false,
      );
    }

    if (isAdminRole(role.roleTitle ?? "")) {
      for (var page in pages) {
        permissionMap[page] = PermissionModel(
          title: page,
          isCreate: true,
          isUpdate: true,
          isDelete: true,
          isView: true,
        );
      }
      permissionMap.refresh();
      return;
    }
    for (var perm in role.permissions ?? []) {
      if (perm.title != null && pages.contains(perm.title)) {
        permissionMap[perm.title!] = perm;
      }
    }

    permissionMap.refresh();
  }

  void togglePermission(String page, String type, bool value) {
    var model = permissionMap[page];
    if (model != null) {
      if (type == 'create') model.isCreate = value;
      if (type == 'update') model.isUpdate = value;
      if (type == 'delete') model.isDelete = value;
      if (type == 'view') model.isView = value;
      permissionMap.refresh();
    }
  }

  Future<void> savePermissions() async {
    if (selectedRole.value == null) return;
    if (selectedRole.value!.id == Constant.adminRoleId ||
        isAdminRole(selectedRole.value!.roleTitle ?? "")) {
      ShowToastDialog.errorToast("Admin permissions cannot be modified".tr);
      return;
    }

    try {
      selectedRole.value!.permissions = permissionMap.values.toList();

      await FirebaseFirestore.instance.collection(CollectionName.rolePermissions).doc(selectedRole.value!.id).set(selectedRole.value!.toJson(), SetOptions(merge: true));

      ShowToastDialog.successToast("Permissions updated successfully".tr);
    } catch (e) {
      ShowToastDialog.errorToast("Error: $e");
    }
  }

  Future<void> removeRole(RolePermissionModel permissionModel) async {
    try {
      Constant.waitingLoader();
      await FirebaseFirestore.instance.collection(CollectionName.rolePermissions).doc(permissionModel.id).delete();
      Get.back();
      ShowToastDialog.successToast("${permissionModel.roleTitle} is deleted...!".tr);
    } catch (error) {
      Get.back();
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    } finally {
      getData();
    }
  }

  int pageRoleValue(String data) {
    if (data == 'All') {
      return roleList.length;
    } else {
      return int.parse(data);
    }
  }

  Future<void> setRolePagination(String page) async {
    totalItemPerPage.value = page;

    int itemPerPage = pageRoleValue(page);

    totalPage.value = (roleList.length / itemPerPage).ceil();

    startIndex.value = (currentPage.value - 1) * itemPerPage;

    endIndex.value = (currentPage.value * itemPerPage) > roleList.length ? roleList.length : (currentPage.value * itemPerPage);

    if (endIndex.value < startIndex.value) {
      currentPage.value = 1;
      setRolePagination(page);
    } else {
      currentPageRoles.value = roleList.sublist(startIndex.value, endIndex.value);
    }
  }
}

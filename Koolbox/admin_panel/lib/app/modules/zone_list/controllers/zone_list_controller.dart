import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/send_notification.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/driver_user_model.dart';
import 'package:admin_panel/app/models/zone_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../constant/collection_name.dart';

class ZoneListController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();
  RxBool isLoading = true.obs;
  RxString title = 'Zone'.tr.obs;

  RxList<ZoneModel> zoneList = <ZoneModel>[].obs;

  // Zone Pagination
  var zoneCurrentPage = 1.obs;
  var zoneStartIndex = 1.obs;
  var zoneEndIndex = 1.obs;
  var zoneTotalPage = 1.obs;
  RxString zoneTotalItemPerPage = '0'.obs;
  RxList<ZoneModel> currentPageZones = <ZoneModel>[].obs;

  @override
  void onInit() async {
    super.onInit();
    zoneTotalItemPerPage.value = Constant.numOfPageIemList.first;
    await getData();
    isLoading.value = false;
  }

  Future<void> getData() async {
    try {
      final data = await FireStoreUtils.getZones();
      if (data!.isNotEmpty) {
        zoneList.value = data;
        zoneList.refresh();
        setZonePagination(zoneTotalItemPerPage.value);
      }
    } catch (e) {
      print("Error fetching zones: $e");
    }
  }

  Future<void> removeZone(ZoneModel zoneModel) async {
    if (zoneModel.defaultZone == true) {
      ShowToastDialog.errorToast("This is default zone, it cannot be deleted".tr);
      return;
    }

    Constant.waitingLoader();

    try {
      await removeZoneFromDrivers(zoneModel);
      await FireStoreUtils.fireStore.collection(CollectionName.zones).doc(zoneModel.id).delete();
      zoneList.removeWhere((e) => e.id == zoneModel.id);
      zoneList.refresh();
      Get.back();
      ShowToastDialog.successToast("Zone deleted successfully!".tr);
    } catch (e) {
      Get.back();
      ShowToastDialog.errorToast("Something went wrong while deleting zone".tr);
    }
  }

  // Wallet Transaction Pagination
  int pageZoneValue(String data) {
    if (data == 'All') {
      return zoneList.length;
    } else {
      return int.parse(data);
    }
  }

  Future<void> setZonePagination(String page) async {
    zoneTotalItemPerPage.value = page;
    int itemPerPage = pageZoneValue(page);
    zoneTotalPage.value = (zoneList.length / itemPerPage).ceil();
    zoneStartIndex.value = (zoneCurrentPage.value - 1) * itemPerPage;
    zoneEndIndex.value = (zoneCurrentPage.value * itemPerPage) > zoneList.length ? zoneList.length : (zoneCurrentPage.value * itemPerPage);
    if (zoneEndIndex.value < zoneStartIndex.value) {
      zoneCurrentPage.value = 1;
      setZonePagination(page);
    } else {
      currentPageZones.value = List<ZoneModel>.from(zoneList.sublist(zoneStartIndex.value, zoneEndIndex.value));
      currentPageZones.refresh();
    }
  }

  Future<void> notifyDriversIfZoneDisabled(ZoneModel zone, bool status) async {
    if (status == true) return;

    try {
      final snap = await FireStoreUtils.fireStore.collection(CollectionName.driver).where('zoneIds', arrayContains: zone.id).get();

      for (var doc in snap.docs) {
        final data = doc.data();
        final driver = DriverUserModel.fromJson(data);

        if (driver.fcmToken != null && driver.fcmToken!.isNotEmpty) {
          try {
            await SendNotification.sendOneNotification(
              isSaveNotification: true,
              token: driver.fcmToken.toString(),
              title: "Zone Disabled ⚠️",
              body: "${zone.name} is now inactive. Please select another zone to continue receiving orders.",
              payload: {
                "type": "zone",
                "zoneId": zone.id,
                "senderId": FireStoreUtils.getCurrentUid(),
                "driverId": driver.driverId,
                "userType": Constant.driver,
              },
              isNewOrder: false,
            );
          } catch (e) {
            print("Zone notify send error for driver ${driver.driverId}: $e");
          }
        }

        try {
          final updatedZoneIds = List<String>.from(driver.zoneIds ?? []);
          updatedZoneIds.remove(zone.id);
          final saved = await FireStoreUtils.updateDriverZoneIds(
            driverId: driver.driverId ?? '',
            zoneIds: updatedZoneIds,
          );
          if (!saved) print("Zone disable driver update failed for ${driver.driverId}");
        } catch (e) {
          print("Zone disable driver update error for driver ${driver.driverId}: $e");
        }
      }
    } catch (e) {
      print("Zone notify error: $e");
    }
  }

  Future<void> removeZoneFromDrivers(ZoneModel zone) async {
    try {
      final snap = await FireStoreUtils.fireStore.collection(CollectionName.driver).where('zoneIds', arrayContains: zone.id).get();

      for (var doc in snap.docs) {
        final data = doc.data();
        final driver = DriverUserModel.fromJson(data);
        driver.zoneIds ??= [];
        driver.zoneIds!.remove(zone.id);

        final saved = await FireStoreUtils.updateDriverZoneIds(
          driverId: driver.driverId ?? '',
          zoneIds: List<String>.from(driver.zoneIds ?? []),
        );
        if (!saved) print("Zone delete driver update failed for ${driver.driverId}");

        if (driver.fcmToken != null && driver.fcmToken!.isNotEmpty) {
          SendNotification.sendOneNotification(
            isSaveNotification: true,
            token: driver.fcmToken.toString(),
            title: "Zone Deleted 🗑️",
            body: "${zone.name} has been removed by admin. It will no longer be assigned for orders.",
            payload: {
              "type": "zone",
              "zoneId": zone.id,
              "senderId": FireStoreUtils.getCurrentUid(),
              "driverId": driver.driverId,
              "userType": Constant.driver,
            },
            isNewOrder: false,
          );
        }
      }
    } catch (e) {
      print("Zone delete driver update error: $e");
    }
  }
}

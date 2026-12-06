// ignore_for_file: unnecessary_overrides, depend_on_referenced_packages

import 'dart:async';
import 'dart:developer' as developer;

import 'package:driver/app/models/customer_user_model.dart';
import 'package:driver/app/models/driver_user_model.dart';
import 'package:driver/app/models/order_model.dart';
import 'package:driver/app/models/owner_model.dart';
import 'package:driver/app/models/vendor_model.dart';
import 'package:driver/app/modules/home_screen/views/widget/reject_order.dart';
import 'package:driver/app/widget/global_widgets.dart';
import 'package:driver/app/widget/text_field_suffix_widget.dart';
import 'package:driver/app/widget/text_widget.dart';
import 'package:driver/constant/collection_name.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/constant/order_status.dart';
import 'package:driver/constant/show_toast_dialogue.dart';
import 'package:driver/constant_widget/round_shape_button.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/font_family.dart';
import 'package:driver/themes/screen_size.dart';
import 'package:driver/utils/dark_theme_provider.dart';
import 'package:driver/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';

class OrdersScreenController extends GetxController {
  RxList<OrderModel> orderCompletedList = <OrderModel>[].obs;
  RxList<OrderModel> rejectOrderListList = <OrderModel>[].obs;

  RxList<String> rejectOrderList = <String>[
    'Vehicle issues',
    'Emergency situations',
    'Busy Schedule',
    'Unsafe Location',
    'Long Distance'
  ].obs;
  RxString selectedRejectOrderReason = "".obs;
  RxString initialTab = "".obs;
  Rx<TextEditingController> otherRejectReasonController =
      TextEditingController().obs;

  Rx<DriverUserModel> driverUserModel = DriverUserModel().obs;
  Rx<OrderModel> orderModel = OrderModel().obs;

  RxList<String> tagsList = <String>[
    "New Order",
    "Completed",
    "Rejected",
  ].obs;
  RxString selectedTags = "New Order".obs;

  RxBool isLoading = true.obs;

  // RxBool driverStatus = false.obs;
  Rx<VendorModel> restaurantModel = VendorModel().obs;
  Rx<CustomerUserModel> customerModel = CustomerUserModel().obs;
  RxBool isLoadingOrderData = false.obs;
  RxBool isRestaurantDataLoading = true.obs;
  Rx<OwnerModel> ownerModel = OwnerModel().obs;

  StreamSubscription? _driverSub;
  StreamSubscription? _orderSub;

  @override
  void onInit() {
    getDriver();
    super.onInit();
  }

  @override
  void onClose() {
    _driverSub?.cancel();
    _orderSub?.cancel();
    super.onClose();
  }

  @override
  void dispose() {
    _driverSub?.cancel();
    _orderSub?.cancel();
    super.dispose();
  }

  Future<void> getDriver() async {
    try {
      isLoading.value = true;
      orderCompletedList.value =
          (await FireStoreUtils.getCompletedOrder()) ?? [];
      rejectOrderListList.value =
          (await FireStoreUtils.getRejectsOrder()) ?? [];

      _driverSub?.cancel();

      _driverSub = FireStoreUtils.fireStore
          .collection(CollectionName.driver)
          .doc(FireStoreUtils.getCurrentUid())
          .snapshots()
          .listen((event) async {
        try {
          if (event.exists) {
            driverUserModel.value = DriverUserModel.fromJson(event.data()!);
            Constant.isDriverOnline.value =
                driverUserModel.value.isOnline ?? false;
            Constant.driverUserModel = driverUserModel.value;

            if (driverUserModel.value.activeOrderIds != null &&
                driverUserModel.value.activeOrderIds!.isNotEmpty) {
              final currentOrderId =
                  driverUserModel.value.activeOrderIds!.first.toString();

              _orderSub?.cancel();

              _orderSub = FireStoreUtils.fireStore
                  .collection(CollectionName.orders)
                  .doc(currentOrderId)
                  .snapshots()
                  .listen((orderEvent) {
                try {
                  if (orderEvent.exists) {
                    orderModel.value = OrderModel.fromJson(orderEvent.data()!);
                    timerForAssignedOrder(currentOrderId);
                    restaurantAndCustomerData(
                      orderModel.value.vendorId.toString(),
                      orderModel.value.customerId.toString(),
                    );
                  } else {
                    orderModel.value = OrderModel();
                  }
                } catch (e, stack) {
                  developer.log("Error in getDriver",
                      error: e, stackTrace: stack);
                } finally {
                  isLoading.value = false;
                  update();
                }
              });
            } else {
              stopTimer();
              _orderSub?.cancel();
              orderModel.value = OrderModel();
              isLoading.value = false;
              update();
            }
          } else {
            isLoading.value = false;
          }
        } catch (e, stack) {
          developer.log("Error in getDriver", error: e, stackTrace: stack);
          isLoading.value = false;
        }
      });
    } catch (e, stack) {
      developer.log("Error in getDriver", error: e, stackTrace: stack);
      isLoading.value = false;
    }
  }

  void openCompletedTab() {
    selectedTags.value = "Completed";
  }

  Future<void> restaurantAndCustomerData(
      String restaurantID, String customerUserID) async {
    try {
      restaurantModel.value =
          (await FireStoreUtils.getRestaurant(restaurantID))!;
      customerModel.value =
          (await FireStoreUtils.getCustomerUserData(customerUserID))!;

      final owner = await FireStoreUtils.getOwnerProfile(
          restaurantModel.value.ownerId.toString());
      if (owner != null) {
        ownerModel.value = owner;
      }
    } catch (e, stack) {
      developer.log("Error in restaurantAndCustomerData",
          error: e, stackTrace: stack);
    } finally {
      isRestaurantDataLoading.value = false;
    }
  }

  StatefulBuilder rejectOrderBottomSheet(
      BuildContext context,
      OrdersScreenController controller,
      DarkThemeProvider themeChange,
      OrderModel bookingModel) {
    return StatefulBuilder(
      builder: (context, setState) {
        return SizedBox(
          height: ScreenSize.height(80, context),
          width: ScreenSize.height(100, context),
          child: Obx(
            () => SingleChildScrollView(
              reverse: true,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        margin: EdgeInsets.only(top: 20),
                        width: 72,
                        height: 8,
                        decoration: BoxDecoration(
                            color: AppThemeData.grey400,
                            borderRadius: BorderRadius.circular(100)),
                      ),
                    ),
                    spaceH(height: 20),
                    TextCustom(
                      title: "Reject Order".tr,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                    TextCustom(
                      title: "Choose a reason for Reject your order.".tr,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: AppThemeData.grey600,
                    ),
                    spaceH(height: 24),
                    ListView.builder(
                      shrinkWrap: true,
                      itemCount: controller.rejectOrderList.length,
                      itemBuilder: (context, index) {
                        return Obx(() => RadioGroup<String>(
                              groupValue:
                                  controller.selectedRejectOrderReason.value,
                              onChanged: (value) {
                                controller.selectedRejectOrderReason.value =
                                    value!;
                                controller.otherRejectReasonController.value
                                    .text = '';
                              },
                              child: RadioListTile(
                                value: controller.rejectOrderList[index],
                                controlAffinity:
                                    ListTileControlAffinity.trailing,
                                contentPadding: EdgeInsets.zero,
                                activeColor: AppThemeData.primary300,
                                title: TextCustom(
                                  title: controller.rejectOrderList[index]
                                      .toString(),
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.primaryWhite
                                      : AppThemeData.primaryBlack,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                  fontFamily: FontFamily.regular,
                                ),
                              ),
                            ));
                      },
                    ),
                    RadioGroup<String>(
                      groupValue: controller.selectedRejectOrderReason.value,
                      onChanged: (value) {
                        controller.selectedRejectOrderReason.value = value!;
                      },
                      child: RadioListTile(
                        value: "Other Reason",
                        controlAffinity: ListTileControlAffinity.trailing,
                        contentPadding: EdgeInsets.zero,
                        activeColor: AppThemeData.primary300,
                        title: TextCustom(
                          title: "Other Reason".tr,
                          color: themeChange.isDarkTheme()
                              ? AppThemeData.primaryWhite
                              : AppThemeData.primaryBlack,
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          fontFamily: FontFamily.regular,
                          textAlign: TextAlign.start,
                        ),
                      ),
                    ),
                    if (controller.selectedRejectOrderReason.value ==
                        "Other Reason")
                      TextFieldWidget(
                        title: "Enter other reason".tr,
                        hintText: "Enter other reason".tr,
                        validator: (value) => value != null && value.isNotEmpty
                            ? null
                            : 'This field required'.tr,
                        controller:
                            controller.otherRejectReasonController.value,
                        onPress: () {},
                      ),
                    spaceH(height: 54),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RoundShapeButton(
                            size: Size(173, ScreenSize.height(6, context)),
                            title: "Keep order".tr,
                            buttonColor: themeChange.isDarkTheme()
                                ? AppThemeData.grey200
                                : AppThemeData.grey200,
                            buttonTextColor: themeChange.isDarkTheme()
                                ? AppThemeData.grey500
                                : AppThemeData.grey500,
                            onTap: () {
                              Navigator.pop(context);
                            }),
                        RoundShapeButton(
                            size: Size(173, ScreenSize.height(6, context)),
                            title: "Reject order".tr,
                            buttonColor: AppThemeData.primary300,
                            buttonTextColor: AppThemeData.primaryWhite,
                            onTap: () async {
                              if (controller.selectedRejectOrderReason.value ==
                                  '') {
                                return ShowToastDialog.showToast(
                                    "Select Reject order reason".tr);
                              }
                              if (controller.selectedRejectOrderReason.value ==
                                      'Other Reason' &&
                                  controller
                                      .otherRejectReasonController.value.text
                                      .trim()
                                      .isEmpty) {
                                return ShowToastDialog.showToast(
                                    "Enter Reject order reason".tr);
                              }

                              final reason = controller
                                          .selectedRejectOrderReason.value ==
                                      'Other Reason'
                                  ? controller
                                      .otherRejectReasonController.value.text
                                      .trim()
                                  : controller.selectedRejectOrderReason.value;
                              bookingModel.orderStatus =
                                  OrderStatus.driverRejected;
                              ShowToastDialog.showLoader("Please Wait..".tr);
                              final rejected = await FireStoreUtils.updateOrder(
                                  bookingModel,
                                  reason: reason);
                              ShowToastDialog.closeLoader();
                              if (!rejected) {
                                ShowToastDialog.showToast(
                                    "Could not reject this order. Refresh and try again."
                                        .tr);
                                return;
                              }
                              Get.offAll(() => RejectOrderView());
                            }),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  RxInt remainingSeconds = 0.obs;
  Timer? timer;
  String? _activeTimerOrderId;

  void timerForAssignedOrder(String orderId) {
    if (_activeTimerOrderId == orderId) return;
    _activeTimerOrderId = orderId;

    int totalSeconds = int.tryParse(Constant.secondsForOrderCancel) ?? 180;

    final assignedAt = orderModel.value.assignedAt;
    if (assignedAt != null) {
      final elapsed = DateTime.now().difference(assignedAt.toDate()).inSeconds;
      final remaining = totalSeconds - elapsed;
      remainingSeconds.value = remaining > 0 ? remaining : 0;
    } else {
      remainingSeconds.value = totalSeconds;
    }

    timer?.cancel();
    if (remainingSeconds.value <= 0) {
      autoRejectAssignedOrder(orderId);
      return;
    }
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (remainingSeconds.value <= 0) {
        t.cancel();
        autoRejectAssignedOrder(orderId);
      } else {
        remainingSeconds.value--;
      }
    });
  }

  Future<void> autoRejectAssignedOrder(String orderId) async {
    try {
      final orderDoc = await FireStoreUtils.fireStore
          .collection(CollectionName.orders)
          .doc(orderId)
          .get();
      if (!orderDoc.exists) return;
      final order = OrderModel.fromJson(orderDoc.data()!);
      if (order.driverId != FireStoreUtils.getCurrentUid()) return;

      // Server-authoritative rejection: the driver_reject transition clears
      // the assignment, records the rejection and updates the driver's
      // active order list atomically. No direct order or driver writes.
      order.orderStatus = OrderStatus.driverRejected;
      await FireStoreUtils.updateOrder(
        order,
        reason: 'Assignment not accepted in time (auto-reject)',
      );

      stopTimer();
      orderModel.value = OrderModel();
      update();
    } catch (e, stack) {
      developer.log("Error in autoRejectAssignedOrder",
          error: e, stackTrace: stack);
    }
  }

  void startSecondsTimer(int seconds, String orderId) {
    remainingSeconds.value = seconds;
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (remainingSeconds.value <= 1) {
        t.cancel();
        stopTimer();
        if (driverUserModel.value.vendorId != null &&
            driverUserModel.value.vendorId!.isNotEmpty)
          autoRejectAssignedOrder(orderId);
      } else {
        remainingSeconds.value--;
      }
    });
  }

  void stopTimer() {
    timer?.cancel();
    timer = null;
    remainingSeconds.value = 0;
    _activeTimerOrderId = null;
  }

  String formatSeconds(int seconds) {
    try {
      final minutes = (seconds ~/ 60).toString();
      final secs = (seconds % 60).toString().padLeft(2, '0');
      return "$minutes:$secs";
    } catch (e, stack) {
      developer.log("Error in formatSeconds", error: e, stackTrace: stack);
      return "00:00";
    }
  }
}

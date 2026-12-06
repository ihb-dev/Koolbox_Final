import 'dart:developer';

import 'package:driver/app/models/customer_user_model.dart';
import 'package:driver/app/models/vendor_model.dart';
import 'package:driver/app/modules/home_screen/controllers/order_verify_otp_controller.dart';
import 'package:driver/app/modules/home_screen/views/widget/complete_delivery.dart';
import 'package:driver/app/widget/text_widget.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/constant/show_toast_dialogue.dart';
import 'package:driver/constant_widget/round_shape_button.dart';
import 'package:driver/services/email_template_service.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/utils/dark_theme_provider.dart';
import 'package:driver/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

class OrderVerifyOtpView extends StatelessWidget {
  const OrderVerifyOtpView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder<OrderVerifyOtpController>(
      init: OrderVerifyOtpController(),
      builder: (controller) {
        return GestureDetector(
          onTap: () {
            if (FocusScope.of(context).hasFocus) {
              FocusScope.of(context).unfocus();
            }
          },
          child: Scaffold(
            backgroundColor: themeChange.isDarkTheme()
                ? AppThemeData.black
                : AppThemeData.white,
            appBar: AppBar(
              forceMaterialTransparency: true,
              backgroundColor: themeChange.isDarkTheme()
                  ? AppThemeData.black
                  : AppThemeData.white,
              centerTitle: true,
              automaticallyImplyLeading: false,
              leading: InkWell(
                onTap: () => Get.back(),
                child: const Icon(Icons.arrow_back_rounded),
              ),
              iconTheme: IconThemeData(
                color: themeChange.isDarkTheme()
                    ? AppThemeData.white
                    : AppThemeData.black,
              ),
            ),
            body: Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 31),
              child: Column(
                children: [
                  TextCustom(
                    title: "Confirm Delivery with OTP".tr,
                    fontSize: 24,
                    maxLine: 2,
                    color: themeChange.isDarkTheme()
                        ? AppThemeData.white
                        : AppThemeData.black,
                    fontWeight: FontWeight.w700,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 33),
                    child: TextCustom(
                      title:
                          "Please enter the 6-digit OTP shared by the customer to confirm successful food delivery."
                              .tr,
                      textAlign: TextAlign.center,
                      maxLine: 2,
                      fontSize: 14,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.white
                          : AppThemeData.black,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  OtpTextField(
                    numberOfFields: 4,
                    filled: true,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    cursorColor: AppThemeData.primary300,
                    borderRadius: BorderRadius.circular(10),
                    borderColor: themeChange.isDarkTheme()
                        ? AppThemeData.grey600
                        : AppThemeData.grey400,
                    enabledBorderColor: themeChange.isDarkTheme()
                        ? AppThemeData.grey600
                        : AppThemeData.grey400,
                    disabledBorderColor: themeChange.isDarkTheme()
                        ? AppThemeData.grey600
                        : AppThemeData.grey400,
                    fillColor: themeChange.isDarkTheme()
                        ? AppThemeData.grey900
                        : AppThemeData.grey50,
                    focusedBorderColor: AppThemeData.primary300,
                    showFieldAsBox: true,
                    onSubmit: (value) {
                      controller.enteredOtp.value = value;
                    },
                    contentPadding: const EdgeInsets.symmetric(vertical: 5),
                  ),
                  const SizedBox(height: 90),
                  RoundShapeButton(
                    size: const Size(200, 45),
                    title: "Verify OTP".tr,
                    buttonColor: AppThemeData.primary300,
                    buttonTextColor: AppThemeData.black,
                    onTap: () async {
                      final deliveryOtp = controller.enteredOtp.value.trim();
                      if (deliveryOtp.length != 4) {
                        ShowToastDialog.showToast(
                            "Please enter the 4 digit delivery code".tr);
                        return;
                      }

                      ShowToastDialog.showLoader("Please Wait..".tr);
                      final wasReported = await FireStoreUtils.updateOrder(
                        controller.orderModel.value,
                        action: 'driver_report_delivery',
                        deliveryOtp: deliveryOtp,
                      );
                      if (!wasReported) {
                        ShowToastDialog.closeLoader();
                        ShowToastDialog.showToast(
                            "The delivery code could not be verified. Please check it and try again."
                                .tr);
                        return;
                      }

                      // Delivery reporting and COD cash reporting are handled
                      // atomically by the server. Wallet settlement and final
                      // order completion are not client-side operations.
                      log("Delivery report accepted for ${controller.orderModel.value.id}");
                      ShowToastDialog.closeLoader();
                      Get.offAll(() => CompleteDeliveryView());
                      CustomerUserModel? userModel =
                          await FireStoreUtils.getCustomerUserData(controller
                              .orderModel.value.customerId
                              .toString());
                      VendorModel? vendorModel =
                          await FireStoreUtils.getRestaurant(
                              controller.orderModel.value.vendorId.toString());
                      if (userModel != null && vendorModel != null) {
                        await EmailTemplateService.sendEmail(
                            type: "order_delivered",
                            orderId: controller.orderModel.value.id?.toString(),
                            toEmail: userModel.email.toString(),
                            variables: {
                              'name': userModel.fullNameString(),
                              'order_id':
                                  controller.orderModel.value.id.toString(),
                              'restaurant_name':
                                  vendorModel.vendorName.toString(),
                              'total_amount': Constant.amountShow(
                                  amount: controller
                                      .orderModel.value.totalAmount
                                      .toString()),
                              'delivery_address': controller
                                      .orderModel.value.customerAddress?.address
                                      .toString() ??
                                  "",
                              'app_name': Constant.appName.value
                            });
                      }
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

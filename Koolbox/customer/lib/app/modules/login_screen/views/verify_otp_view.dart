// ignore_for_file: prefer_const_constructors_in_immutables

import 'package:customer/app/models/user_model.dart';
import 'package:customer/app/modules/account_disabled_screen.dart';
import 'package:customer/app/modules/dashboard_screen/views/dashboard_screen_view.dart';
import 'package:customer/app/modules/login_screen/controllers/verify_otp_controller.dart';
import 'package:customer/app/modules/signup_screen/views/signup_screen_view.dart';
import 'package:customer/app/widget/global_widgets.dart';
import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/constant_widgets/round_shape_button.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/themes/common_ui.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:customer/utils/notification_service.dart';
import 'package:customer/utils/preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';

import 'package:get/get.dart';

import 'package:provider/provider.dart';

import '../../../../themes/screen_size.dart';

class VerifyOtpView extends GetView<VerifyOtpController> {
  VerifyOtpView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder(
        init: VerifyOtpController(),
        builder: (controller) {
          return Scaffold(
            backgroundColor: themeChange.isDarkTheme()
                ? AppThemeData.grey1000
                : AppThemeData.grey50,
            appBar: UiInterface.customAppBar(context, themeChange, "",
                backgroundColor: Colors.transparent),
            body: Form(
              key: controller.verifyOTPFormKey,
              child: SingleChildScrollView(
                child: Padding(
                  padding: paddingEdgeInsets(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildTopWidget(context),
                      buildEmailPasswordWidget(context),
                      spaceH(height: 34),
                      Obx(
                        () => controller.enableResend.value
                            ? Center(
                                child: GestureDetector(
                                  onTap: () {
                                    controller.enterMobileNumberController
                                        .sendCode();
                                  },
                                  child: TextCustom(
                                    title: "Resend OTP".tr,
                                    fontSize: 16,
                                    color: AppThemeData.accent300,
                                    fontFamily: FontFamily.regular,
                                    isUnderLine: true,
                                  ),
                                ),
                              )
                            : Center(
                                child: RichText(
                                  text: TextSpan(
                                    text: "Didn’t received it? Retry in ".tr,
                                    style: TextStyle(
                                      fontFamily: FontFamily.regular,
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.grey200
                                          : AppThemeData.grey800,
                                      fontSize: 16,
                                    ),
                                    children: [
                                      TextSpan(
                                        text:
                                            "00:${controller.secondsRemaining.value.toString().padLeft(2, '0')} sec"
                                                .tr,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          color: AppThemeData.accent300,
                                          fontFamily: FontFamily.regular,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                      ),
                      spaceH(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: Obx(
                              () => RoundShapeButton(
                                title: "Verify OTP".tr,
                                buttonColor:
                                    controller.isVerifyOTPButtonEnabled.value
                                        ? AppThemeData.orange300
                                        : themeChange.isDarkTheme()
                                            ? AppThemeData.grey800
                                            : AppThemeData.grey200,
                                buttonTextColor:
                                    controller.isVerifyOTPButtonEnabled.value
                                        ? AppThemeData.grey50
                                        : AppThemeData.grey500,
                                onTap: () async {
                                  if (controller.otpCode.value.length == 6) {
                                    ShowToastDialog.showLoader("Verify".tr);
                                    try {
                                      PhoneAuthCredential credential =
                                          PhoneAuthProvider.credential(
                                              verificationId: controller
                                                  .verificationId.value,
                                              smsCode:
                                                  controller.otpCode.value);
                                      String fcmToken =
                                          await NotificationService.getToken();

                                      final signInCredential =
                                          await FirebaseAuth.instance
                                              .signInWithCredential(credential);
                                      // ------------------ New User ------------------
                                      if (signInCredential
                                          .additionalUserInfo!.isNewUser) {
                                        UserModel userModel = UserModel();
                                        userModel.id =
                                            signInCredential.user!.uid;
                                        userModel.countryCode =
                                            controller.countryCode.value;
                                        userModel.phoneNumber = controller
                                            .mobileNumberController.value.text;
                                        userModel.loginType =
                                            Constant.phoneLoginType;
                                        userModel.fcmToken = fcmToken;
                                        ShowToastDialog.closeLoader();
                                        Get.off(SignupScreenView(), arguments: {
                                          "userModel": userModel
                                        });
                                        return;
                                      }
                                      // ------------------ Existing User ------------------
                                      final userExist =
                                          await FireStoreUtils.userExistOrNot(
                                              signInCredential.user!.uid);
                                      if (!userExist) {
                                        UserModel userModel = UserModel();
                                        userModel.id =
                                            signInCredential.user!.uid;
                                        userModel.countryCode =
                                            controller.countryCode.value;
                                        userModel.phoneNumber = controller
                                            .mobileNumberController.value.text;
                                        userModel.loginType =
                                            Constant.phoneLoginType;
                                        userModel.fcmToken = fcmToken;
                                        Get.off(SignupScreenView(), arguments: {
                                          "userModel": userModel
                                        });
                                        return;
                                      }
                                      UserModel? userModel =
                                          await FireStoreUtils.getUserProfile(
                                              signInCredential.user!.uid);
                                      if (userModel == null) {
                                        UserModel userModel = UserModel();
                                        userModel.id =
                                            signInCredential.user!.uid;
                                        userModel.countryCode =
                                            controller.countryCode.value;
                                        userModel.phoneNumber = controller
                                            .mobileNumberController.value.text;
                                        userModel.loginType =
                                            Constant.phoneLoginType;
                                        userModel.fcmToken = fcmToken;
                                        Get.off(SignupScreenView(), arguments: {
                                          "userModel": userModel
                                        });
                                        return;
                                      }

                                      Constant.userModel = userModel;
                                      userModel.fcmToken = fcmToken;
                                      await FireStoreUtils.updateUser(
                                          userModel);
                                      if (userModel.isActive == true) {
                                        Preferences.setBoolean(
                                            Preferences.isFinishOnBoardingKey,
                                            true);
                                        await Constant.getAddress();
                                        Get.offAll(
                                            () => DashboardScreenView());
                                      } else {
                                        Get.offAll(
                                            const AccountDisabledScreen());
                                      }
                                    } catch (e) {
                                      ShowToastDialog.showToast(
                                          "Invalid verification code.".tr);
                                    } finally {
                                      ShowToastDialog.closeLoader();
                                    }
                                  } else {
                                    ShowToastDialog.showToast(
                                        "Please enter a valid OTP.".tr);
                                  }
                                },
                                size: Size(358, ScreenSize.height(6, context)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        });
  }

  SizedBox buildTopWidget(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return SizedBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextCustom(
            title: "Verify Your Mobile Number".tr,
            fontFamily: FontFamily.bold,
            fontSize: 24,
            color: themeChange.isDarkTheme()
                ? AppThemeData.grey50
                : AppThemeData.grey900,
          ),
          RichText(
            text: TextSpan(
              text:
                  "${"Please enter the Verification code, we sent to".tr} \n${Constant.maskMobileNumber(countryCode: controller.countryCode.value, mobileNumber: controller.mobileNumberController.value.text)} ",
              style: TextStyle(
                fontFamily: FontFamily.regular,
                color: themeChange.isDarkTheme()
                    ? AppThemeData.grey400
                    : AppThemeData.grey600,
                fontSize: 16,
              ),
              children: [
                TextSpan(
                  text: "Change Number".tr,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppThemeData.accessibleBrandAccent(
                        isDarkTheme: themeChange.isDarkTheme()),
                    fontFamily: FontFamily.regular,
                    decoration: TextDecoration.underline,
                  ),
                  recognizer: TapGestureRecognizer()..onTap = () => Get.back(),
                ),
              ],
            ),
          ),
          spaceH(height: 24),
        ],
      ),
    );
  }

  OtpTextField buildEmailPasswordWidget(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return OtpTextField(
      numberOfFields: 6,
      filled: true,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      cursorColor: AppThemeData.orange300,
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
      focusedBorderColor: AppThemeData.orange300,
      showFieldAsBox: true,
      onSubmit: (value) {
        controller.otpCode.value = value;
        controller.isVerifyOTPButtonEnabled.value = true;
      },
      contentPadding: const EdgeInsets.symmetric(vertical: 5),
    );
  }
}

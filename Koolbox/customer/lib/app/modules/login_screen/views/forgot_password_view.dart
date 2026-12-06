// ignore_for_file: deprecated_member_use, must_be_immutable, depend_on_referenced_packages

import 'package:customer/app/modules/login_screen/controllers/forgot_password_controller.dart';
import 'package:customer/app/modules/login_screen/views/login_screen_view.dart';
import 'package:customer/app/modules/signup_screen/views/signup_screen_view.dart';
import 'package:customer/app/widget/global_widgets.dart';
import 'package:customer/app/widget/text_field_widget.dart';
import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/constant_widgets/round_shape_button.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:provider/provider.dart';

import '../../../../themes/common_ui.dart';

class ForgotPassword extends GetView<ForgotPasswordController> {
  const ForgotPassword({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder(
        init: ForgotPasswordController(),
        builder: (controller) {
          return Scaffold(
            appBar: UiInterface.customAppBar(context, themeChange, "",
                backgroundColor: Colors.transparent),
            backgroundColor: themeChange.isDarkTheme()
                ? AppThemeData.grey1000
                : AppThemeData.grey50,
            body: Form(
              key: controller.forgotPasswordFormKey,
              child: SingleChildScrollView(
                  child: Padding(
                padding: paddingEdgeInsets(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildTopWidget(context),
                    buildEmailPasswordWidget(context),
                    spaceH(height: 34),
                    Row(
                      children: [
                        Expanded(
                          child: RoundShapeButton(
                            title: "Send".tr,
                            buttonColor: AppThemeData.orange300,
                            buttonTextColor: AppThemeData.primaryWhite,
                            onTap: () async {
                              if (controller
                                  .resetEmailController.value.text.isNotEmpty) {
                                try {
                                  await controller.resetPassword(controller
                                      .resetEmailController.value.text);
                                  ShowToastDialog.closeLoader();
                                  ShowToastDialog.showToast(
                                      "Password reset link sent successfully."
                                          .tr);
                                  Get.offAll(LoginScreenView());
                                } catch (e) {
                                  ShowToastDialog.showToast("Error".tr);
                                } finally {
                                  ShowToastDialog.closeLoader();
                                }
                              } else {
                                ShowToastDialog.showToast(
                                    "Please enter a valid email".tr);
                              }
                            },
                            size: const Size(350, 55),
                          ),
                        ),
                      ],
                    ),
                    spaceH(height: 20),
                    GestureDetector(
                      onTap: () => Get.offAll(LoginScreenView()),
                      child: Center(
                        child: TextCustom(
                          title: "Back to Sign In".tr,
                          fontFamily: FontFamily.regular,
                          color: themeChange.isDarkTheme()
                              ? AppThemeData.grey100
                              : AppThemeData.grey1000,
                          isUnderLine: true,
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
            ),
            bottomNavigationBar: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  RichText(
                    text: TextSpan(
                        text: "Didn’t have an account? ".tr,
                        style: TextStyle(
                            fontSize: 14,
                            color: themeChange.isDarkTheme()
                                ? AppThemeData.grey200
                                : AppThemeData.grey800,
                            fontFamily: FontFamily.light),
                        children: [
                          TextSpan(
                            text: "Sign Up".tr,
                            style: TextStyle(
                              fontSize: 14,
                              color: AppThemeData.accessibleBrandAccent(
                                  isDarkTheme: themeChange.isDarkTheme()),
                              fontFamily: FontFamily.medium,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () => Get.to(
                                    SignupScreenView(),
                                    arguments: {
                                      "type": Constant.emailLoginType
                                    },
                                  ),
                          )
                        ]),
                  ),
                ],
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
            title: "Forgot Your Password?".tr,
            fontFamily: FontFamily.bold,
            fontSize: 24,
            color: themeChange.isDarkTheme()
                ? AppThemeData.grey50
                : AppThemeData.grey900,
          ),
          TextCustom(
              title: "Enter the email to recover the password".tr,
              fontSize: 14,
              fontFamily: FontFamily.regular,
              color: themeChange.isDarkTheme()
                  ? AppThemeData.grey50
                  : AppThemeData.grey900,
              textAlign: TextAlign.start),
          spaceH(height: 24),
        ],
      ),
    );
  }

  TextFieldWidget buildEmailPasswordWidget(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return TextFieldWidget(
      title: "Email".tr,
      hintText: "Enter Email".tr,
      validator: (value) => Constant.validateEmail(value),
      controller: controller.resetEmailController.value,
      prefix: SvgPicture.asset(
        "assets/icons/ic_mail.svg",
        color: themeChange.isDarkTheme()
            ? AppThemeData.grey600
            : AppThemeData.grey400,
      ),
      onPress: () {},
    );
  }
}

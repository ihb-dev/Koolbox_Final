// ignore_for_file: deprecated_member_use, must_be_immutable, depend_on_referenced_packages, use_super_parameters

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:provider/provider.dart';
import 'package:restaurant/app/modules/login_screen/controllers/login_screen_controller.dart';
import 'package:restaurant/app/modules/signup_screen/views/signup_screen_view.dart';
import 'package:restaurant/app/routes/app_pages.dart';
import 'package:restaurant/app/widget/global_widgets.dart';
import 'package:restaurant/app/widget/text_field_widget.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant/show_toast_dialogue.dart';
import 'package:restaurant/constant_widgets/round_shape_button.dart';
import 'package:restaurant/themes/app_fonts.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/utils/dark_theme_provider.dart';

class ForgotPassword extends GetView<LoginScreenController> {
  const ForgotPassword({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return Scaffold(
      appBar: AppBar(
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark, // Android → black
          statusBarBrightness: Brightness.light, // iOS → black
        ),
        backgroundColor: themeChange.isDarkTheme()
            ? AppThemeData.grey1000
            : AppThemeData.grey50,
      ),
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
                      buttonColor: AppThemeData.primary300,
                      buttonTextColor: AppThemeData.primaryWhite,
                      onTap: () async {
                        if (controller
                            .resetEmailController.value.text.isNotEmpty) {
                          try {
                            await controller.resetPassword(
                                controller.resetEmailController.value.text);
                            ShowToastDialog.closeLoader();
                            ShowToastDialog.toast(
                                "Reset password link sent successfully.".tr);
                            Get.offAllNamed(Routes.LOGIN_SCREEN);
                          } catch (e) {
                            ShowToastDialog.toast("Error".tr);
                            ShowToastDialog.closeLoader();
                          }
                        } else {
                          ShowToastDialog.toast(
                              "Please enter a valid email address.".tr);
                        }
                      },
                      size: const Size(350, 55),
                    ),
                  ),
                ],
              ),
              spaceH(height: 20),
              GestureDetector(
                onTap: () => Get.offAllNamed(Routes.LOGIN_SCREEN),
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
                  text: "Didn’t have an account?".tr,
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
                          color: themeChange.isDarkTheme()
                              ? AppThemeData.primary200
                              : AppThemeData.primary500,
                          fontFamily: FontFamily.medium),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () => Get.to(() => SignupScreenView(),
                            arguments: {"type": Constant.emailLoginType}),
                    )
                  ]),
            ),
          ],
        ),
      ),
    );
  }

  SizedBox buildTopWidget(BuildContext context) {
    try {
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
              textAlign: TextAlign.center,
            ),
            spaceH(height: 24)
          ],
        ),
      );
    } catch (e) {
      return SizedBox(
        child: TextCustom(
          title: "Something went wrong".tr,
          color: Colors.red,
          fontSize: 16,
        ),
      );
    }
  }

  Widget buildEmailPasswordWidget(BuildContext context) {
    try {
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
    } catch (e) {
      return Padding(
        padding: const EdgeInsets.all(8.0),
        child: TextCustom(
            title: "Failed to load input field".tr,
            color: Colors.red,
            fontSize: 16),
      );
    }
  }
}

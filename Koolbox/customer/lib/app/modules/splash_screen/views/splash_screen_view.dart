// ignore_for_file: depend_on_referenced_packages

import 'package:customer/app/widget/global_widgets.dart';
import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:provider/provider.dart';
import '../controllers/splash_screen_controller.dart';

class SplashScreenView extends GetView<SplashScreenController> {
  const SplashScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder(
      init: SplashScreenController(),
      builder: (GetxController controller) {
        return Container(
          color: themeChange.isDarkTheme()
              ? AppThemeData.darkBackground
              : AppThemeData.lightBackground,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  "assets/images/koolbox_symbol.png",
                  height: 80,
                  width: 80,
                ),
                spaceH(height: 16),
                Obx(() => TextCustom(
                      title: Constant.displayName,
                      fontSize: 20,
                      fontFamily: FontFamily.bold,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.lightSurface
                          : AppThemeData.lightText,
                    )),
                TextCustom(
                  title: "Quick Bites, Big Delights".tr,
                  fontSize: 14,
                  fontFamily: FontFamily.italic,
                  color: themeChange.isDarkTheme()
                      ? AppThemeData.darkSecondaryText
                      : AppThemeData.lightSecondaryText,
                )
              ],
            ),
          ),
        );
      },
    );
  }
}

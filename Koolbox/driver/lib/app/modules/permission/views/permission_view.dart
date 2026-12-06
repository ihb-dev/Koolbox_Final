import 'package:driver/app/widget/text_widget.dart';
import 'package:driver/constant_widget/round_shape_button.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/font_family.dart';
import 'package:driver/utils/dark_theme_provider.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../controllers/permission_controller.dart';

class PermissionView extends GetView<PermissionController> {
  const PermissionView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return GetBuilder(
      init: PermissionController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: themeChange.isDarkTheme()
              ? AppThemeData.darkBackGroundColor
              : AppThemeData.grey50,
          resizeToAvoidBottomInset: false,
          body: Padding(
            padding: EdgeInsets.fromLTRB(
                30, MediaQuery.of(context).padding.top + 30, 24, 0),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  TextCustom(
                    title: "Permissions Required".tr,
                    fontSize: 28,
                    fontFamily: FontFamily.bold,
                    textAlign: TextAlign.center,
                    color: themeChange.isDarkTheme()
                        ? AppThemeData.grey50
                        : AppThemeData.grey1000,
                  ),
                  TextCustom(
                    title:
                        "To provide food delivery services smoothly, we need access to the following on your device."
                            .tr,
                    fontSize: 16,
                    fontFamily: FontFamily.regular,
                    textAlign: TextAlign.center,
                    maxLine: 5,
                    color: themeChange.isDarkTheme()
                        ? AppThemeData.grey50
                        : AppThemeData.grey1000,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Image.asset("assets/animation/no_permission.gif",
                        height: 150, width: 150),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      child: TextCustom(
                        title:
                            "• Location Access – “To receive orders and navigate to restaurants and customers.\n\n"
                            "• The app needs your current location to assign orders nearby.\n\n"
                            "• Without it, the system can’t know which orders you can accept efficiently.\n\n"
                            "• Location helps the system prioritize drivers closest to the restaurant or customer, which improves delivery speed.",
                        fontSize: 16,
                        fontFamily: FontFamily.medium,
                        textAlign: TextAlign.start,
                        maxLine: 25,
                        color: themeChange.isDarkTheme()
                            ? AppThemeData.grey100
                            : AppThemeData.grey900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 30.0, vertical: 16.0),
            child: RoundShapeButton(
                title: "Allow Permission".tr,
                buttonColor: AppThemeData.primary300,
                buttonTextColor: AppThemeData.primaryWhite,
                onTap: () {
                  controller.forceRequestPermissions();
                },
                size: Size(0, 48)),
          ),
        );
      },
    );
  }
}

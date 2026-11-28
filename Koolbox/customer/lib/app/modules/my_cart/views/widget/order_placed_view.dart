import 'package:customer/app/modules/dashboard_screen/views/dashboard_screen_view.dart';
import 'package:customer/app/widget/global_widgets.dart';
import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant_widgets/round_shape_button.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../themes/screen_size.dart';

class OrderPlacedView extends GetView {
  const OrderPlacedView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return Container(
      decoration: BoxDecoration(
          gradient: LinearGradient(
              colors: [AppThemeData.brandPrimary, AppThemeData.brandSecondary],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter)),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  Image.asset(
                    "assets/animation/order_placed.gif",
                    height: 90,
                    width: 90,
                  ),
                  spaceH(height: 20),
                  TextCustom(
                    title: "Order Placed".tr,
                    fontSize: 28,
                    fontFamily: FontFamily.bold,
                    color: AppThemeData.lightText,
                  ),
                  spaceH(height: 4),
                  TextCustom(
                    title:
                        "Your order has been placed successfully. you can track the delivery in the order section"
                            .tr,
                    fontSize: 14,
                    maxLine: 4,
                    fontFamily: FontFamily.light,
                    color: AppThemeData.lightText,
                  ),
                  spaceH(height: 42),
                  RoundShapeButton(
                      title: "Back to Home".tr,
                      textSize: 18,
                      buttonColor: themeChange.isDarkTheme()
                          ? AppThemeData.surface1000
                          : AppThemeData.surface50,
                      buttonTextColor: themeChange.isDarkTheme()
                          ? AppThemeData.grey400
                          : AppThemeData.grey600,
                      onTap: () {
                        Get.offAll(const DashboardScreenView());
                      },
                      size: Size(358, ScreenSize.height(6, context)))
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

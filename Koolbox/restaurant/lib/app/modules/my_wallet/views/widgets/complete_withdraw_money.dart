// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/app/modules/dashboard_screen/views/dashboard_screen_view.dart';
import 'package:restaurant/app/modules/my_wallet/controllers/my_wallet_controller.dart';
import 'package:restaurant/app/widget/global_widgets.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant_widgets/round_shape_button.dart';
import 'package:restaurant/themes/app_fonts.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/themes/screen_size.dart';
import 'package:restaurant/utils/dark_theme_provider.dart';

class CompleteWithdrawView extends StatelessWidget {
  const CompleteWithdrawView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return WillPopScope(
      onWillPop: () async {
        Get.offAll(() => DashboardScreenView());
        return false;
      },
      child: GetBuilder(
          init: MyWalletController(),
          builder: (controller) {
            return Container(
              height: ScreenSize.height(100, context),
              width: ScreenSize.width(100, context),
              decoration: BoxDecoration(
                  gradient: themeChange.isDarkTheme()
                      ? LinearGradient(
                          colors: [
                              AppThemeData.primary300,
                              AppThemeData.primary100,
                            ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter)
                      : LinearGradient(
                          colors: [
                              AppThemeData.primary300,
                              AppThemeData.primary500,
                            ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 120,
                    width: 120,
                    child: Image.asset(
                      "assets/animation/order_delivered.gif",
                    ),
                  ),
                  spaceH(height: 42),
                  Padding(
                    padding: paddingEdgeInsets(horizontal: 16, vertical: 0),
                    child: TextCustom(
                      title: "Withdrawal Successful!".tr,
                      maxLine: 2,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.grey1000
                          : AppThemeData.grey100,
                      fontSize: 24,
                      fontFamily: FontFamily.bold,
                    ),
                  ),
                  Padding(
                    padding: paddingEdgeInsets(horizontal: 27, vertical: 0),
                    child: TextCustom(
                      title:
                          "Your withdrawal request has been processed successfully. The amount will be credited to your bank account shortly."
                              .tr,
                      maxLine: 4,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.grey1000
                          : AppThemeData.grey100,
                      fontSize: 16,
                      fontFamily: FontFamily.regular,
                    ),
                  ),
                  spaceH(height: 52),
                  Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          child: RoundShapeButton(
                              size: Size(0, ScreenSize.height(6, context)),
                              title: "Continue".tr,
                              buttonColor: themeChange.isDarkTheme()
                                  ? AppThemeData.primaryWhite
                                  : AppThemeData.primaryBlack,
                              buttonTextColor: themeChange.isDarkTheme()
                                  ? AppThemeData.grey1000
                                  : AppThemeData.grey100,
                              onTap: () {
                                Get.offAll(() => DashboardScreenView(),
                                    arguments: 4);
                              }),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
    );
  }
}

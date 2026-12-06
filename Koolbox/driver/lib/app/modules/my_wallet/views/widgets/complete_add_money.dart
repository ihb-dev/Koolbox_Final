import 'package:driver/app/modules/home_screen/controllers/home_screen_controller.dart';
import 'package:driver/app/modules/my_wallet/views/my_wallet_view.dart';
import 'package:driver/app/widget/global_widgets.dart';
import 'package:driver/app/widget/text_widget.dart';
import 'package:driver/constant_widget/round_shape_button.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/font_family.dart';
import 'package:driver/themes/screen_size.dart';
import 'package:driver/utils/dark_theme_provider.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:provider/provider.dart';

class CompleteAddMoneyView extends StatelessWidget {
  const CompleteAddMoneyView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder(
        init: HomeScreenController(),
        builder: (controller) {
          return Container(
            height: ScreenSize.height(100, context),
            width: ScreenSize.width(100, context),
            decoration: BoxDecoration(
                gradient: themeChange.isDarkTheme()
                    ? const LinearGradient(
                        colors: [
                            Color(0xff04BF55),
                            Color(0xff9AE9BD),
                          ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter)
                    : const LinearGradient(
                        colors: [
                            Color(0xff04BF55),
                            Color(0xff025024),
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
                  padding: paddingEdgeInsets(horizontal: 27, vertical: 0),
                  child: TextCustom(
                    title: "Money Added Successfully!".tr,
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
                        "Your wallet has been credited successfully. You can now accept orders and continue deliveries without interruption."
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
                              Get.offAll(() => MyWalletView());
                            }),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        });
  }
}

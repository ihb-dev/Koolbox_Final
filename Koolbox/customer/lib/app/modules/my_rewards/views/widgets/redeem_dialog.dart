// ignore_for_file: deprecated_member_use

import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant_widgets/round_shape_button.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../controllers/my_rewards_controller.dart';

class RedeemDialog extends StatelessWidget {
  final MyRewardsController controller;

  const RedeemDialog({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final setting = controller.rewardSetting.value;
    final points = controller.currentPoints;
    final rate = setting.conversionRateDouble;
    final amount = rate > 0 ? points / rate : 0.0;

    return Dialog(
      backgroundColor: themeChange.isDarkTheme()
          ? AppThemeData.grey900
          : AppThemeData.primaryWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppThemeData.primary500.withOpacity(0.12),
              ),
              child: const Icon(Icons.stars_rounded,
                  color: AppThemeData.primary500, size: 30),
            ),
            const SizedBox(height: 14),
            TextCustom(
              title: "Convert to Wallet".tr,
              fontFamily: FontFamily.bold,
              fontSize: 18,
              color: themeChange.isDarkTheme()
                  ? AppThemeData.grey50
                  : AppThemeData.grey1000,
            ),
            const SizedBox(height: 6),
            TextCustom(
              title:
                  "All your reward points will be converted into wallet balance."
                      .tr,
              fontFamily: FontFamily.regular,
              fontSize: 13,
              textAlign: TextAlign.center,
              color: themeChange.isDarkTheme()
                  ? AppThemeData.grey400
                  : AppThemeData.grey600,
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: themeChange.isDarkTheme()
                    ? AppThemeData.grey800
                    : AppThemeData.grey50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: themeChange.isDarkTheme()
                      ? AppThemeData.grey700
                      : AppThemeData.grey100,
                ),
              ),
              child: Column(
                children: [
                  _row(
                    themeChange,
                    label: "Reward Points".tr,
                    value: "$points pts",
                    valueBold: true,
                  ),
                  const SizedBox(height: 8),
                  Divider(
                    height: 1,
                    color: themeChange.isDarkTheme()
                        ? AppThemeData.grey700
                        : AppThemeData.grey100,
                  ),
                  const SizedBox(height: 8),
                  _row(
                    themeChange,
                    label: "Conversion Rate".tr,
                    value:
                        "${rate.toStringAsFixed(0)} pts = 1 ${Constant.currencyDisplaySymbol}",
                  ),
                  const SizedBox(height: 8),
                  Divider(
                    height: 1,
                    color: themeChange.isDarkTheme()
                        ? AppThemeData.grey700
                        : AppThemeData.grey100,
                  ),
                  const SizedBox(height: 8),
                  _row(
                    themeChange,
                    label: "You'll receive".tr,
                    value:
                        Constant.amountShow(amount: amount.toStringAsFixed(2)),
                    valueColor: AppThemeData.primary500,
                    valueBold: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(
                        color: themeChange.isDarkTheme()
                            ? AppThemeData.grey700
                            : AppThemeData.grey200,
                      ),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    child: TextCustom(
                      title: "Cancel".tr,
                      fontFamily: FontFamily.medium,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.grey50
                          : AppThemeData.grey1000,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RoundShapeButton(
                    title: "Convert".tr,
                    buttonColor: AppThemeData.primary500,
                    buttonTextColor: AppThemeData.primaryWhite,
                    onTap: () async {
                      Get.back();
                      await controller.redeemAll();
                    },
                    size: const Size(double.infinity, 48),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(
    DarkThemeProvider themeChange, {
    required String label,
    required String value,
    bool valueBold = false,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextCustom(
          title: label,
          fontFamily: FontFamily.regular,
          fontSize: 13,
          color: themeChange.isDarkTheme()
              ? AppThemeData.grey400
              : AppThemeData.grey600,
        ),
        TextCustom(
          title: value,
          fontFamily: valueBold ? FontFamily.bold : FontFamily.medium,
          fontSize: 13,
          color: valueColor ??
              (themeChange.isDarkTheme()
                  ? AppThemeData.grey50
                  : AppThemeData.grey1000),
        ),
      ],
    );
  }
}

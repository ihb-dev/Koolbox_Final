import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/app/widget/global_widgets.dart';
import 'package:customer/constant_widgets/top_widget.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/themes/common_ui.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

class AddMoneyDialogView extends StatelessWidget {
  const AddMoneyDialogView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final foreground =
        themeChange.isDarkTheme() ? AppThemeData.grey100 : AppThemeData.grey900;

    return Scaffold(
      appBar: UiInterface.customAppBar(
        context,
        themeChange,
        "Add Money".tr,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Padding(
          padding: paddingEdgeInsets(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildTopWidget(
                context,
                "Add Money".tr,
                "Wallet top-ups are not available yet.".tr,
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: themeChange.isDarkTheme()
                      ? AppThemeData.grey900
                      : AppThemeData.grey50,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextCustom(
                      title:
                          "Wallet balance can currently be credited only by an authorized Koolbox administrator."
                              .tr,
                      fontSize: 16,
                      fontFamily: FontFamily.medium,
                      color: foreground,
                      maxLine: 4,
                    ),
                    const SizedBox(height: 12),
                    TextCustom(
                      title:
                          "Approved wallet funding options may be added here in a future release."
                              .tr,
                      fontSize: 14,
                      fontFamily: FontFamily.regular,
                      color: foreground,
                      maxLine: 4,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Center(
                child: TextButton(
                  onPressed: Get.back,
                  child: Text("Close".tr),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

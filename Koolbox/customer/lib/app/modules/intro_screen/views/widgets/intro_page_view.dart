// ignore_for_file: depend_on_referenced_packages

import 'package:cached_network_image/cached_network_image.dart';
import 'package:customer/app/modules/intro_screen/controllers/intro_screen_controller.dart';
import 'package:customer/app/modules/login_screen/views/login_screen_view.dart';
import 'package:customer/app/widget/global_widgets.dart';
import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant_widgets/round_shape_button.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:customer/utils/preferences.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:provider/provider.dart';
import '../../../../../themes/responsive.dart';
import '../../../../../themes/screen_size.dart';

class IntroScreenPage extends StatelessWidget {
  final String title;
  final String body;
  final Color textColor;
  final String image;
  final String imageDarkMode;

  const IntroScreenPage({
    super.key,
    required this.title,
    required this.body,
    required this.textColor,
    required this.image,
    required this.imageDarkMode,
  });

  Widget _onboardingImage(String source) {
    const fallback = 'assets/images/landing_page.png';
    Widget localFallback() => Image.asset(fallback, fit: BoxFit.contain);
    if (source.startsWith('assets/')) {
      return Image.asset(source, fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => localFallback());
    }
    final uri = Uri.tryParse(source);
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
      return localFallback();
    }
    return CachedNetworkImage(
      imageUrl: source,
      fit: BoxFit.contain,
      placeholder: (context, url) => Constant.loader(),
      errorWidget: (context, url, error) => localFallback(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder<IntroScreenController>(
        builder: (controller) {
          int index = controller.currentPage.value;

          return SafeArea(
            child: Container(
            width: Responsive.width(100, context),
            height: Responsive.height(100, context),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: themeChange.isDarkTheme()
                    ? [AppThemeData.darkSurface, AppThemeData.darkBackground]
                    : [AppThemeData.lightBackground, AppThemeData.lightSurface],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                index != 0
                    ? Padding(
                        padding: paddingEdgeInsets(horizontal: 0, vertical: 20),
                        child: GestureDetector(
                          onTap: () {
                            index = index - 1;
                            controller.pageController.jumpToPage(index);
                          },
                          child: Container(
                            margin: EdgeInsets.only(top: 12),
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: themeChange.isDarkTheme()
                                  ? AppThemeData.grey1000
                                  : AppThemeData.grey50,
                            ),
                            width: 40,
                            height: 40,
                            child: Icon(
                              Icons.arrow_back_ios_new,
                              size: 18,
                              color: themeChange.isDarkTheme()
                                  ? AppThemeData.grey100
                                  : AppThemeData.grey900,
                            ),
                          ),
                        ),
                      )
                    : Padding(
                        padding: paddingEdgeInsets(horizontal: 0, vertical: 32),
                        child: SizedBox(),
                      ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      TextCustom(
                          title: title,
                          fontSize: 28,
                          fontFamily: FontFamily.bold,
                          color: textColor),
                      const SizedBox(height: 7),
                      TextCustom(
                        title: body,
                        textAlign: TextAlign.start,
                        fontFamily: FontFamily.light,
                        fontSize: 16,
                        color: themeChange.isDarkTheme()
                            ? AppThemeData.grey50
                            : AppThemeData.grey1000,
                      ),
                      spaceH(height: 16),
                      Flexible(
                        child: Center(
                          child: _onboardingImage(
                            themeChange.isDarkTheme() ? imageDarkMode : image,
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: RoundShapeButton(
                                size: Size(0, ScreenSize.height(6, context)),
                                title: "Skip".tr,
                                buttonColor: themeChange.isDarkTheme()
                                    ? AppThemeData.grey700
                                    : AppThemeData.grey300,
                                buttonTextColor: themeChange.isDarkTheme()
                                    ? AppThemeData.grey50
                                    : AppThemeData.grey1000,
                                onTap: () {
                                  Preferences.setBoolean(
                                      Preferences.isFinishOnBoardingKey, true);
                                  Get.offAll(LoginScreenView());
                                }),
                          ),
                          spaceW(width: 12),
                          Expanded(
                            child: RoundShapeButton(
                                size: Size(0, ScreenSize.height(6, context)),
                                title: "Next".tr,
                                buttonColor: AppThemeData.orange300,
                                buttonTextColor: AppThemeData.primaryWhite,
                                onTap: () {
                                  if (index ==
                                      controller.onboardingList.length - 1) {
                                    Preferences.setBoolean(
                                        Preferences.isFinishOnBoardingKey,
                                        true);
                                    Get.offAll(LoginScreenView());
                                  } else {
                                    index = index + 1;
                                    controller.pageController.jumpToPage(index);
                                  }
                                }),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ),
          );
        });
  }
}

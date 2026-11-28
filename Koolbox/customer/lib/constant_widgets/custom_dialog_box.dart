// ignore_for_file: strict_top_level_inference

import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/themes/responsive.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:flutter/material.dart';

class CustomDialogBox extends StatelessWidget {
  final String title, descriptions, positiveString, negativeString;
  final Widget img;
  final Function() positiveClick;
  final Function() negativeClick;
  final DarkThemeProvider themeChange;
  final Color? negativeButtonColor;
  final Color? positiveButtonColor;
  final Color? negativeButtonTextColor;
  final Color? positiveButtonTextColor;
  final Color? negativeButtonBorderColor;
  final Color? positiveButtonBorderColor;

  const CustomDialogBox(
      {super.key,
      required this.title,
      required this.descriptions,
      required this.img,
      required this.positiveClick,
      required this.negativeClick,
      required this.positiveString,
      required this.negativeString,
      required this.themeChange,
      this.negativeButtonColor,
      this.positiveButtonColor,
      this.negativeButtonTextColor,
      this.positiveButtonTextColor,
      this.negativeButtonBorderColor,
      this.positiveButtonBorderColor});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppThemeData.radiusDialog),
      ),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: contentBox(context),
    );
  }

  Container contentBox(context) {
    final negativeBackground = negativeButtonColor ?? AppThemeData.danger300;
    final positiveBackground = positiveButtonColor ?? AppThemeData.orange300;
    final negativeForeground = AppThemeData.readableForeground(
        negativeBackground,
        negativeButtonTextColor ?? AppThemeData.primaryWhite);
    final positiveForeground = AppThemeData.readableForeground(
      positiveBackground,
      positiveButtonTextColor ?? AppThemeData.lightText,
    );

    return Container(
      padding: const EdgeInsets.only(left: 20, top: 20, right: 20, bottom: 20),
      decoration: BoxDecoration(
        shape: BoxShape.rectangle,
        color: themeChange.isDarkTheme()
            ? AppThemeData.darkElevatedSurface
            : AppThemeData.lightSurface,
        borderRadius: BorderRadius.circular(AppThemeData.radiusDialog),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          img,
          const SizedBox(
            height: 20,
          ),
          Visibility(
            visible: title.isNotEmpty,
            child: TextCustom(
              title: title,
              fontSize: 20,
              fontFamily: FontFamily.bold,
              color: themeChange.isDarkTheme()
                  ? AppThemeData.grey50
                  : AppThemeData.grey1000,
            ),
          ),
          const SizedBox(
            height: 5,
          ),
          Visibility(
            visible: descriptions.isNotEmpty,
            child: TextCustom(
              maxLine: 3,
              title: descriptions,
              fontSize: 14,
              color: themeChange.isDarkTheme()
                  ? AppThemeData.grey50
                  : AppThemeData.grey1000,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () {
                    negativeClick();
                  },
                  child: Container(
                    width: Responsive.width(100, context),
                    height: 58,
                    decoration: BoxDecoration(
                      color: negativeBackground,
                      borderRadius:
                          BorderRadius.circular(AppThemeData.radiusMedium),
                      border: Border.all(
                          color:
                              negativeButtonBorderColor ?? negativeBackground),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        TextCustom(
                          title: negativeString.toString(),
                          textAlign: TextAlign.center,
                          fontSize: 14,
                          color: negativeForeground,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(
                width: 10,
              ),
              Expanded(
                child: InkWell(
                  onTap: () {
                    positiveClick();
                  },
                  child: Container(
                    width: Responsive.width(100, context),
                    height: 58,
                    decoration: BoxDecoration(
                      color: positiveBackground,
                      borderRadius:
                          BorderRadius.circular(AppThemeData.radiusMedium),
                      border: Border.all(
                          color:
                              positiveButtonBorderColor ?? positiveBackground),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        TextCustom(
                          title: positiveString.toString(),
                          textAlign: TextAlign.center,
                          fontSize: 14,
                          color: positiveForeground,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}

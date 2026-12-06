import 'package:driver/app/widget/global_widgets.dart';
import 'package:driver/themes/font_family.dart';
import 'package:driver/utils/dark_theme_provider.dart';
import 'package:flutter/material.dart';
import '../app/widget/text_widget.dart';
import '../themes/app_colors.dart';

class NoDataView extends StatelessWidget {
  final double? height;
  final String? title;
  final int? maxLines;
  final DarkThemeProvider themeChange;

  const NoDataView({
    super.key,
    required this.themeChange,
    this.height,
    required this.title,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Center(
            child: Image.asset(
              "assets/animation/no_data_found.gif",
              height: 100.0,
              width: 100.0,
            ),
          ),
          spaceH(height: 10),
          TextCustom(
            title: title ?? "No Data Found",
            fontSize: 18,
            fontFamily: FontFamily.bold,
            color: themeChange.isDarkTheme()
                ? AppThemeData.grey200
                : AppThemeData.grey800,
            maxLine: maxLines ?? 2,
          ),
        ],
      ),
    );
  }
}
